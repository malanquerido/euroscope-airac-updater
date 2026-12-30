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
    # Keep both reference tables aligned with the actual template.
    foreach ($doc in 'README.md','README.de.md') {
        $rows = Get-Content (Join-Path $PSScriptRoot "../$doc") | Where-Object { $_ -match '^\| `\w+` \|' }
        $entries = $template -match '^\w+='
        Assert-Setup ($rows.Count -eq $entries.Count) "Unexpected setting count in $doc."
        foreach ($entry in $entries) {
            $name = ($entry -split '=', 2)[0]
            $row = @($rows | Where-Object { $_.StartsWith('| `' + $name + '` |') })
            Assert-Setup ($row.Count -eq 1) "Missing or duplicate $name in $doc."
            if ($doc -eq 'README.md') {
                Assert-Setup ($row[0].EndsWith(' | ' + ($entry -split '\t# ',2)[1] + ' |')) "Stale comment for $name."
            }
        }
    }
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
    foreach ($line in 'backupdir=relative', "backupdir=$root", 'frsscturl=https://example.org/file.txt',
                      'defaultserver=two words', 'vatsimrating=5', 'packagedir=', 'esdocsdir=', 'esappdir=') {
        $key = ($line -split '=')[0]
        Set-Content -LiteralPath $path -Value ($merged -replace "^$key=.*", $line) -Encoding UTF8
        $message = Invoke-Setup 43
        Assert-Setup ($message -match "$key -") "Missing validation for $key."
    }
    Write-Host 'PASS paths, ZIP URL, server and unused rating'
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

    # Exercise the actual backup block with disposable folders only.
    $start = $source.IndexOf('# Keep backup and package paths')
    $backup = [scriptblock]::Create($source.Substring($start, $source.IndexOf('# EXTRACT THE LATEST PACKAGE') - $start))
    function Write-HostClean {}
    function Stop-UpdateWithError($message) { throw $message }
    $packagefir = 'EDGG'
    $packagefile = Join-Path $root 'input.zip'
    foreach ($usesubdirs in 'Y','N') {
        $docsPath = Join-Path $root "Docs $usesubdirs"
        $data = New-Item -ItemType Directory -Path (Join-Path $docsPath 'EDGG') -Force
        Set-Content (Join-Path $data.FullName 'old.txt') 'original'
        Set-Content (Join-Path $docsPath 'EDGG.prf') 'profile'
        $backupPath = Join-Path $data.FullName 'nested'
        $blocked = $false
        try { & $backup } catch { $blocked = $_.Exception.Message -like 'Check backupdir*' }
        Assert-Setup ($blocked -and (Test-Path $data.FullName)) 'Overlapping backup was accepted.'
        $backupPath = Join-Path $docsPath '_Backups'
        & $backup
        Assert-Setup ((Get-Content (Join-Path $backupPath 'EDGG/old.txt')) -eq 'original') 'Package backup missing.'
        Assert-Setup ((Test-Path (Join-Path $backupPath 'EDGG.prf')) -eq ($usesubdirs -eq 'N')) 'Wrong backup layout.'
    }
    Write-Host 'PASS backup paths and package layouts'

    $start = $source.IndexOf('function Set-EuroScopeSettings')
    . ([scriptblock]::Create($source.Substring($start, $source.IndexOf('function Add-EuroScopePluginEntry') - $start)))
    $file = Join-Path $root 'Plugins.txt'
    Set-Content $file @('PLUGINS','CDM Plugin:X:1','Other:X:2','CDM Plugin:X:3','END')
    $settings = @{ 'CDM Plugin:X' = 1413; 'WeatherReader:BoxPositionGround' = '1566,45' }
    foreach ($pass in 1,2) {
        Set-EuroScopeSettings $file $settings
        Assert-Setup (((Get-Content $file) -join '|') -ceq 'PLUGINS|CDM Plugin:X:1413|Other:X:2|WeatherReader:BoxPositionGround:1566,45|END') 'Incorrect plugin settings.'
    }
    Set-Content $file 'm_ScreenNumber:1'
    Set-EuroScopeSettings $file @{ m_ScreenNumber = 0; m_ScreenPosition = 6 }
    Assert-Setup (((Get-Content $file) -join '|') -ceq 'm_ScreenNumber:0|m_ScreenPosition:6') 'Incorrect screen settings.'
    Set-Content $file @('//Window_CARD=old','Window_CARD=1,2,3','Window_CARD_extra=4')
    Set-EuroScopeSettings $file @{ Window_CARD = '3,4,5'; Missing = 1 } -Separator '=' -ExistingOnly
    Assert-Setup (((Get-Content $file) -join '|') -ceq '//Window_CARD=old|Window_CARD=3,4,5|Window_CARD_extra=4') 'TopSky comments or unrelated keys changed.'
    Set-Content $file @("LastSession`tserver`tOLD","LastSession`tatis_url0`turl")
    Set-EuroScopeSettings $file @{ "LastSession`tserver" = 'AUTOMATIC'; "LastSession`tpassword" = '' } -Separator "`t"
    Assert-Setup (((Get-Content $file) -join '|') -ceq "LastSession`tserver`tAUTOMATIC|LastSession`tatis_url0`turl|LastSession`tpassword`t") 'Incorrect tab-separated profile settings.'
    Write-Host 'PASS custom settings, duplicate removal and repeated updates'
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}

# Feed AeroNav table rows to the real selector without launching Edge.
if ($env:OS -eq 'Windows_NT') { Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes }
else { Add-Type 'namespace Windows.Automation { public enum TreeScope { Children, Descendants } }' }
$start = $source.IndexOf('function Get-AeroNavLabel')
. ([scriptblock]::Create($source.Substring($start, $source.IndexOf('function Close-AeroNavWindow') - $start)))
$rows = foreach ($name in 'EXCXO EXCXO-Install','EXCXO EXCXO-vNAAATS','EDXX FIS','EDGG Full_Package','EDMM Full-Package','EDWW Full-Package-Update','EDWW Full-Package') {
    $row = [pscustomobject]@{ Current = @{ Name = "ES $name 2612 / 01 4 2026-11-30 09:43:59" } }
    $row | Add-Member ScriptMethod FindAll { return $this }
    $row
}
foreach ($fir in 'EDGG','EDMM','EDWW','EDXX','EXCXO') {
    $pattern = (Get-AeroNavLabel $fir) -replace '-', '[-_ ]'
    $selected = Select-AeroNavPackage $fir $pattern $rows $null $null
    Assert-Setup ($selected -and $selected.Element.Current.Name -notmatch 'Install|Update') "Wrong AeroNav package for $fir."
}
Write-Host 'PASS AeroNav package selection for all five FIRs'

# Simulate a login link that remains visible while Edge redirects.
$link = [pscustomobject]@{ Current = @{ IsEnabled = $true }; Clicks = 0 }
$link | Add-Member ScriptMethod GetCurrentPattern { return $this }
$link | Add-Member ScriptMethod Invoke { $this.Clicks++ }
$document = [pscustomobject]@{ Link = $link }
$document | Add-Member ScriptMethod FindFirst { return $this.Link }
$window = [pscustomobject]@{ Current = @{ NativeWindowHandle = 42 } }
function Write-HostClean($Message, $PaddingLines) {}
$start = $source.IndexOf('$login = $document.FindFirst')
$poll = [scriptblock]::Create('foreach ($i in 1..3) {' + $source.Substring($start, $source.IndexOf('foreach ($control', $start) - $start) + '}')
foreach ($isNewWindow in $false, $true) {
    $loginWindow = $null
    . $poll
    Assert-Setup ($link.Clicks -eq [int]$isNewWindow) 'Login should run once and only in a new window.'
}
$link | Add-Member ScriptMethod GetCurrentPattern { throw 'Unavailable' } -Force
Assert-Setup (!(Start-AeroNavLogin $link $null)) 'Manual sign-in fallback failed.'
Write-Host 'PASS AeroNav login and manual fallback'
