# Exercise only the self-update block, with no network or EuroScope access.
$ErrorActionPreference = 'Stop'
$source = Get-Content (Join-Path $PSScriptRoot '../src/powershell/update.ps1') -Raw
$parseErrors = $null
$null = [Management.Automation.Language.Parser]::ParseInput($source, [ref]$null, [ref]$parseErrors)
if ($parseErrors) { throw ($parseErrors | Out-String) }
$start = $source.IndexOf('# UPDATE THIS SCRIPT BEFORE')
$end = $source.IndexOf('# SET NEEDED VARIABLES', $start)
$root = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$origRoot = New-Item -ItemType Directory -Path $root
$customSample = Join-Path $root "custom-sample.ps1"
$block = Join-Path $root 'check.ps1'
$zip = Join-Path $root 'fixture.zip'
$scriptversion = 'v20261218-9'
function Write-HostClean($Message, $PaddingLines) {}
function Invoke-RestMethod($Uri, [switch]$UseBasicParsing, $UserAgent, $TimeoutSec, $ErrorAction) {
    $calls.checks++
    if ($Uri -ne 'https://api.github.com/repos/malanquerido/euroscope-airac-updater/releases/latest') { throw 'Wrong endpoint' }
    if ($case -eq 'offline') { throw 'Offline' }
    return $release
}
function Invoke-WebRequest($Uri, [switch]$UseBasicParsing, $TimeoutSec, $OutFile, $ErrorAction) {
    $calls.downloads++
    if ($Uri -ne $asset.browser_download_url) { throw 'Wrong asset' }
    Copy-Item $zip $OutFile
}
try {
    # Run the real configuration code in the temporary installation folder.
    $defaults = $source.Substring($source.IndexOf('$defaultConfig ='), $source.IndexOf('# SET VERSION') - $source.IndexOf('$defaultConfig ='))
    $configStart = $source.IndexOf('$configFile =')
    $init = [scriptblock]::Create($defaults + $source.Substring($configStart, $start - $configStart))
    . $init
    if ($config.autoupdate -ne 'Y') { throw 'New installations must enable self-updates.' }
    Set-Content $configFile 'autoupdate=N'
    . $init
    if ($config.autoupdate -ne 'N') { throw 'Existing opt-out was overwritten.' }
    Write-Host 'PASS new installation and existing opt-out'

    Set-Content $block ($source.Substring($start, $end-$start) + "`nexit 0")
    $payload = New-Item -ItemType Directory -Path (Join-Path $root 'payload')
    Set-Content "$payload/custom-sample.ps1" '# new sample'
    Set-Content "$payload/update.ps1" '$scriptversion = "v20261218-10"'
    Compress-Archive "$payload/*" $zip
    $digest = 'sha256:' + (Get-FileHash $zip).Hash.ToLowerInvariant()
    foreach ($case in 'disabled','offline','same','older','preview','badTag','missing','badHash','wrongVersion','upgrade') {
        $calls = @{ checks = 0; downloads = 0 }
        $config = @{ autoupdate = 'Y' }
        $tag = 'v20261218-10'
        switch ($case) {
            disabled { $config.autoupdate = 'N' }
            same { $tag = $scriptversion }
            older { $tag = 'v20261217-99' }
            badTag { $tag = 'latest' }
            wrongVersion { $tag = 'v20261219-1' }
        }
        $asset = @{ name = 'euroscope-airac-updater.zip'; digest = $digest
            browser_download_url = "https://github.com/malanquerido/euroscope-airac-updater/releases/download/$tag/euroscope-airac-updater.zip" }
        $release = @{ tag_name = $tag; assets = @($asset); prerelease = ($case -eq 'preview') }
        if ($case -eq 'missing') { $release.assets = @() }
        if ($case -eq 'badHash') { $asset.digest = 'sha256:' + ('0' * 64) }
        foreach ($file in 'update.ps1','custom-sample.ps1','custom.ps1','config.txt') { Set-Content "$root/$file" '# original' }
        & $block
        $success = $case -eq 'upgrade'
        if ($LASTEXITCODE -ne (42 * [int]$success) -or $calls.checks -ne [int]($case -ne 'disabled') -or
            $calls.downloads -ne [int]($case -in 'badHash','wrongVersion','upgrade')) { throw "Unexpected control flow in $case" }
        foreach ($file in 'update.ps1','custom-sample.ps1','custom.ps1','config.txt') {
            $expected = '# original'
            if ($success -and (Test-Path "$payload/$file")) { $expected = Get-Content "$payload/$file" }
            if ((Get-Content "$root/$file") -ne $expected) { throw "Unexpected $file in $case" }
        }
        Write-Host "PASS $case"
    }
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}
