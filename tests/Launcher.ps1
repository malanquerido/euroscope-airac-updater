# Smoke-test the actual Windows launcher in a disposable OneDrive-style path.
$ErrorActionPreference = 'Stop'
$root = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$folder = Join-Path $root 'OneDrive - Test\EuroScope Updater'
$config = Join-Path $folder 'config.txt'
$oldTemp = $env:TEMP

function Invoke-Launcher([string[]]$Expected, [string[]]$Forbidden) {
    $outFile = Join-Path $root 'stdout.txt'
    $errFile = Join-Path $root 'stderr.txt'
    # A short invalid filename stops the last run before package acquisition.
    $process = Start-Process -FilePath $env:ComSpec -ArgumentList '/d /c run.bat' -WorkingDirectory $folder -PassThru -NoNewWindow -RedirectStandardInput (Join-Path $root "input.txt") -RedirectStandardOutput $outFile -RedirectStandardError $errFile
    if (!$process.WaitForExit(30000)) {
        taskkill.exe /PID $process.Id /T /F | Out-Null
        throw 'Launcher timed out.'
    }
    $process.WaitForExit()
    $output = [IO.File]::ReadAllText($outFile)
    if ((Get-Item -LiteralPath $errFile).Length) { throw ([IO.File]::ReadAllText($errFile)) }
    foreach ($text in $Expected) {
        if (!$output.Contains($text)) { throw "Missing launcher message: $text" }
    }
    foreach ($text in $Forbidden) {
        if ($output.Contains($text)) { throw "Unexpected launcher message: $text" }
    }
}
try {
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $env:TEMP = $root
    foreach ($file in 'update.ps1','run.bat') {
        Copy-Item (Join-Path $PSScriptRoot "../src/powershell/$file") $folder
    }
    # A lingering -NoExit shell would execute this sentinel after setup.
    Set-Content (Join-Path $root 'input.txt') 'Write-Host UNEXPECTED_SHELL' -Encoding ASCII
    # Windows PowerShell suppresses the Read-Host label with redirected input.
    # Verify the welcome warning and the response to the supplied FIR input.
    $welcomeWarning = 'EuroScope MUST NOT be started'
    Invoke-Launcher @('First-time setup','config.txt','run.bat') @($welcomeWarning,'Check config.txt','UNEXPECTED_SHELL')
    if (!(Test-Path -LiteralPath $config -PathType Leaf)) { throw 'Missing config beside run.bat.' }
    Write-Host 'PASS launcher creates configuration and stops'

    $lines = Get-Content -LiteralPath $config
    $settings = @{
        autoupdate='N'; startes='invalid'; esappdir=$folder; esdocsdir=$folder
        packagedir=$folder; backupdir=(Join-Path $root 'Backup')
    }
    $edited = foreach ($line in $lines) {
        $key = ($line -split '=', 2)[0]
        if ($settings.ContainsKey($key)) { "$key=$($settings[$key])" }
        elseif ($key -ne 'realname') { $line }
    }
    Set-Content -LiteralPath $config -Value $edited -Encoding UTF8
    Invoke-Launcher @('Missing settings added','realname -','obscallsign -','vatsimcid -','vatsimrating -','startes -') @($welcomeWarning,'First-time setup','UNEXPECTED_SHELL')
    Write-Host 'PASS launcher reports missing and invalid settings together'

    $ready = (Get-Content -LiteralPath $config) -replace '^vatsimcid=.*','vatsimcid=1234567' -replace '^realname=.*','realname=Example Controller' -replace '^obscallsign=.*','obscallsign=AB_OBS' -replace '^vatsimrating=.*','vatsimrating=4' -replace '^startes=.*','startes=N'
    Set-Content -LiteralPath $config -Value $ready -Encoding UTF8
    $hash = (Get-FileHash -LiteralPath $config).Hash
    Set-Content (Join-Path $root 'input.txt') 'bad' -Encoding ASCII
    Invoke-Launcher @($welcomeWarning,"Your input 'bad' was invalid") @('First-time setup','Check config.txt')
    if ((Get-FileHash -LiteralPath $config).Hash -ne $hash) { throw 'Valid configuration changed.' }
    Write-Host 'PASS launcher accepts corrected settings and reaches FIR prompt'
} finally {
    $env:TEMP = $oldTemp
    Remove-Item -LiteralPath $root -Recurse -Force
}
