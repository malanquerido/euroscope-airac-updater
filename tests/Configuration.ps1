# Exercise the exact startup block with temporary files and no network calls.
$ErrorActionPreference = 'Stop'
$source = Get-Content (Join-Path $PSScriptRoot '../src/powershell/update.ps1') -Raw
$root = Join-Path ([IO.Path]::GetTempPath()) ("Airac test " + [guid]::NewGuid())
$origRoot = $root
$path = Join-Path $root 'config.txt'
$check = Join-Path $root 'startup.ps1'
function Assert-Setup($condition, $message) {
    if (!$condition) { throw $message }
}
function Invoke-Setup([int]$expected) {
    $message = & $check 6>&1 | Out-String -Width 4096
    Assert-Setup ($LASTEXITCODE -eq $expected) "Unexpected setup status. Expected $expected."
    Assert-Setup ($message -notmatch 'private-test') 'A secret appeared in setup output.'
    return $message
}
New-Item -ItemType Directory -Path $root | Out-Null
try {
    $defaults = $source.Substring($source.IndexOf('$defaultConfig ='), $source.IndexOf('# HELPER FUNCTION FOR HOST WRITES') - $source.IndexOf('$defaultConfig ='))
    $start = $source.IndexOf('$configFile =')
    $init = $source.Substring($start, $source.IndexOf('# UPDATE THIS SCRIPT BEFORE') - $start)
    Set-Content -LiteralPath $check -Value ($defaults + $init + @'
if ($config.vatsimpasswd -and $config.vatsimpasswd -ne 'private-test#x=y') { throw 'Password changed.' }
if ($config.vatsimrating -ne '6') { throw 'Incorrect EuroScope rating.' }
if ($config.autoupdate -ne 'N') { throw 'Opt-out lost.' }
exit 0
'@)
    $message = Invoke-Setup 43
    Assert-Setup ($message -match 'First-time setup' -and $message -match 'run.bat') 'First-run instructions missing.'
    $template = Get-Content -LiteralPath $path
    Assert-Setup ($template -match '^autoupdate=Y') 'Self-update default missing.'
    $message = Invoke-Setup 43
    foreach ($key in 'vatsimcid','realname','obscallsign','vatsimrating') {
        Assert-Setup ($message -match $key) "Missing placeholder warning for $key."
    }
    Write-Host 'PASS first run and required placeholders'

    New-Item -ItemType File -Path (Join-Path $root 'EuroScope.exe') | Out-Null
    $valid = @(
        '# Personal comment'
        'packagedir=' + $root
        'esdocsdir=' + $root
        'esappdir=' + $root
        'backupdir=' + (Join-Path $root 'New Backups')
        'vatsimcid=1234567'
        'vatsimrating=c3'
        'obscallsign=AB_OBS'
        'realname=Example Controller'
        'futureOption=keep-me'
        '# SET SCRIPT OPTIONS'
        'autoupdate=N'
        'startes=y'
    )
    Set-Content -LiteralPath $path -Value $valid -Encoding UTF8
    $message = Invoke-Setup 0
    Assert-Setup ($message -match 'defaultserver' -and $message -match 'usesubdirs') 'Added defaults not reported.'
    $merged = Get-Content -LiteralPath $path
    $keys = @($merged -match '^\w+=' -replace '=.*$','' -ne 'futureOption')
    $expectedKeys = @($template -match '^\w+=' -replace '=.*$','')
    Assert-Setup (($keys -join ',') -eq ($expectedKeys -join ',')) 'Settings not in template order.'
    foreach ($line in $valid) { Assert-Setup ($merged -ccontains $line) 'Existing line lost.' }
    $hash = (Get-FileHash -LiteralPath $path).Hash
    $null = Invoke-Setup 0
    Assert-Setup ((Get-FileHash -LiteralPath $path).Hash -eq $hash) 'Valid configuration was rewritten.'
    Write-Host 'PASS ordered migration, blank optional credentials and existing preferences'

    $secret = $merged -replace '^vatsimpasswd=.*','vatsimpasswd=private-test#x=y'
    Set-Content -LiteralPath $path -Value $secret -Encoding UTF8
    $null = Invoke-Setup 0
    $bad = $secret -notmatch '^realname=' -replace '^vatsimcid=.*','vatsimcid=abc' -replace '^startes=.*','startes=maybe' -replace '^usecustomfiles=.*','usecustomfiles=Y' -replace '^customfilesdir=.*','customfilesdir=' -replace '^vatsimrating=.*','vatsimrating=-1'
    Set-Content -LiteralPath $path -Value $bad -Encoding UTF8
    $message = Invoke-Setup 43
    foreach ($key in 'realname','vatsimcid','startes','customfilesdir','vatsimrating') {
        Assert-Setup ($message -match $key) "Missing validation for $key."
    }
    Assert-Setup ((Get-Content -LiteralPath $path) -contains 'startes=maybe') 'Invalid user value overwritten.'
    Write-Host 'PASS multiple configuration issues and confidential output'

    foreach ($option in 'autoupdate','usesubdirs','usecustomfiles','delpackage','startes') {
        Set-Content -LiteralPath $path -Value ($merged -replace "^$option=.*", "$option=invalid") -Encoding UTF8
        $message = Invoke-Setup 43
        Assert-Setup ($message -match "$option - enter Y or N") "Invalid $option was accepted."
    }
    foreach ($key in 'vatsimcid','realname','obscallsign','vatsimrating') {
        Set-Content -LiteralPath $path -Value ($merged -replace "^$key=.*", "$key=") -Encoding UTF8
        $message = Invoke-Setup 43
        Assert-Setup ($message -match "$key -") "Blank $key was accepted."
    }
    $legacy = $merged -replace '^vatsimpasswd=.*','vatsimpasswd=PASSWORD' -replace '^hoppiecode=.*','hoppiecode=YOUR-HOPPIE-CODE'
    Set-Content -LiteralPath $path -Value $legacy -Encoding UTF8
    $message = Invoke-Setup 43
    Assert-Setup ($message -match 'vatsimpasswd' -and $message -match 'hoppiecode') 'Legacy placeholders accepted.'
    Set-Content -LiteralPath $path -Value ($valid + 'realname=duplicate' + 'private-test') -Encoding UTF8
    $hash = (Get-FileHash -LiteralPath $path).Hash
    $message = Invoke-Setup 43
    Assert-Setup ($message -match 'duplicate' -and $message -match 'name=value') 'Malformed input ignored.'
    Assert-Setup ((Get-FileHash -LiteralPath $path).Hash -eq $hash) 'Ambiguous file was rewritten.'
    Write-Host 'PASS switch validation, blank required fields, legacy placeholders and ambiguous input'
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}
