param([string]$origRoot)

# SET VALUES FOR INITIAL RUN
# Edit config.txt beside run.bat. This template also supplies missing settings during upgrades.
$defaultConfig = @"
# SET VARIABLES
packagedir=$($env:USERPROFILE)\Downloads	# Folder for downloaded ZIP packages
esdocsdir=$($env:USERPROFILE)\AppData\Roaming\EuroScope	# EuroScope data folder
esappdir=$(${env:PROGRAMFILES(X86)})\EuroScope	# Folder containing EuroScope.exe
backupdir=$($env:USERPROFILE)\AppData\Roaming\EuroScope\_Backups	# Full backup path, different from esdocsdir
customfilesdir=$($env:USERPROFILE)\AppData\Roaming\EuroScope\_Custom	# Source folder when usecustomfiles=Y
frsscturl=	# Optional URL for FRS_SCT.zip
vatsimcid=0000000	# Required numeric VATSIM ID
vatsimpasswd=	# Optional password, stored in plain text
vatsimrating=0	# Required rating or number (S1=1, S2=2, S3=3, C1=4, C3=6)
defaultserver=AUTOMATIC	# VATSIM server name or AUTOMATIC
obscallsign=XX_OBS	# Required observer callsign ending in _OBS
realname=YourName	# Required real name
hoppiecode=	# Optional Hoppie code, stored in plain text

# SET SCRIPT OPTIONS
autoupdate=Y	# Update this script from GitHub Releases (Y/N)
usesubdirs=Y	# Use a separate folder for each package (Y/N)
usecustomfiles=N	# Copy files from customfilesdir (Y/N)
delpackage=N	# Delete the ZIP after installation (Y/N)
startes=Y	# Start EuroScope after a successful update (Y/N)
"@

# Align generated comments after Windows paths have been expanded.
$template = $defaultConfig -split '\r?\n'
$width = ($template -replace '\t#.*$' | Measure-Object -Property Length -Maximum).Maximum
# Leave room on either side of the placeholder lengths within a tab stop.
$width = [int]([Math]::Ceiling($width / 8) * 8 + 1)
$defaultConfig = $(foreach ($line in $template) {
    $setting, $comment = $line -split '\t#', 2
    if ($comment) { $setting.PadRight($width) + "`t#" + $comment } else { $line }
}) -join [Environment]::NewLine

<# ########################################################################
##############        BASE CODE OF THE SCRIPT FOLLOWS        ##############
##############      PUT LOCAL PREFERENCES IN custom.ps1      ##############
######################################################################## #>

# SET VERSION
$scriptversion = "v20261230-49"  # Must match the release tag.
$compatibleairac =	"2603"			# TO BE INCREMENTED BY DEVELOPER ON SIGNIFICANT SCRIPT CHANGES

# HELPER FUNCTION FOR HOST WRITES
function Write-HostClean {
    param([string]$Message, [int]$PaddingLines = 30, [ConsoleColor]$ForegroundColor)

    $colors = @{}
    if ($PSBoundParameters.ContainsKey('ForegroundColor')) { $colors.ForegroundColor = $ForegroundColor }
    Write-Host (("`n" * $PaddingLines) + $Message + "`n`n") @colors
}

# HELPER FUNCTION TO CATCH ERRORS
function Stop-UpdateWithError([string]$Message) {
    if ($Message) { Write-HostClean $Message -PaddingLines 0 -ForegroundColor Yellow }
    if ($origRoot) { exit 1 } # Let the launcher prompt for a restart.

    if ([Console]::IsInputRedirected) {
        # Override -NoExit only in the PowerShell process launched for this script.
        $launchArguments = [Environment]::GetCommandLineArgs()
        if ($launchArguments -contains '-NoExit' -and $launchArguments -contains $scriptSource) {
            [Environment]::Exit(1)
        }
        exit 1
    }
    Write-HostClean 'Press any key to start over or close this window manually.' -PaddingLines 1
    [void][Console]::ReadKey($true)
}
trap { Stop-UpdateWithError $_; break }

# LAUNCH EACH ATTEMPT FROM LOCAL TEMP WHEN RUNNING FROM ONEDRIVE
$scriptSource = $PSCommandPath
$localCopy = Join-Path $env:TEMP "EuroScope_UpdateTemp_Run.ps1"
if (-not $origRoot) {
    # Keep using config.txt from the original directory.
    $origRootValue = Split-Path $scriptSource -Parent
    $runPath = if ($scriptSource -like '*OneDrive*') { $localCopy } else { $scriptSource }
    while ($true) {
        try {
            if ($runPath -ne $scriptSource) {
                [System.IO.File]::WriteAllBytes($runPath, [System.IO.File]::ReadAllBytes($scriptSource))
            }
            powershell.exe -ExecutionPolicy Bypass -File $runPath -origRoot $origRootValue
        } catch {
            Stop-UpdateWithError $_
            continue
        }
        if ($LASTEXITCODE -eq 0) { exit 0 }
        if ($LASTEXITCODE -eq 43) {
            if (![Console]::IsInputRedirected) {
                Write-Host '  [Enter] Open config.txt in Notepad'
                Write-Host '  [Esc]   Exit and edit manually'
                do { $key = [Console]::ReadKey($true).Key } until ($key -in 'Enter','Escape')
                if ($key -eq 'Enter') {
                    $path = Join-Path $origRootValue 'config.txt'
                    try {
                        Start-Process -FilePath "$env:SystemRoot\System32\notepad.exe" -ArgumentList ('"{0}"' -f $path) -ErrorAction Stop
                    } catch {
                        Write-Warning "Could not open Notepad. Open $path manually. Press any key to exit."
                        [void][Console]::ReadKey($true)
                    }
                }
            }
            # Close run.bat's dedicated -NoExit host after setup, never an existing shell.
            $launchArguments = [Environment]::GetCommandLineArgs()
            if ($launchArguments -contains '-NoExit' -and $launchArguments -contains $scriptSource) {
                [Environment]::Exit(0)
            }
            exit 0
        }
        if ($LASTEXITCODE -eq 42) { continue } # Run the newly installed script.
        Stop-UpdateWithError
    }
}

# HELPER FUNCTIONS TO FIND AND DOWNLOAD THE LATEST PACKAGE IN TABLE ON AERONAV WEBSITE
function Get-AeroNavLabel($Fir) {
    switch ($Fir) {
        'EXCXO' { 'EXCXO-vNAAATS' }
        'EDXX'  { 'FIS' }
        default { 'Full-Package' }
    }
}

function Select-AeroNavPackage($Fir, $LabelPattern, $Rows, $RowType, $TextType) {
    $pattern = "^ES\s+$Fir\s+$LabelPattern\s+(?<cycle>\d{4})\s*/\s*(?<revision>\d{1,2})\s+(?<version>\d{1,4})\s+(?<released>\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})(?:\s|$)"
    $packages = foreach ($row in $Rows) {
        $text = ($row.FindAll([Windows.Automation.TreeScope]::Children, $RowType) | ForEach-Object { $_.Current.Name.Trim() }) -join ' '
        if ($text -notmatch '^ES\s+') {
            $text = ($row.FindAll([Windows.Automation.TreeScope]::Descendants, $TextType) | ForEach-Object { $_.Current.Name.Trim() }) -join ' '
        }
        if ($text -notmatch $pattern) { continue }
        [pscustomobject]@{
            Cycle = [int]$Matches.cycle
            Revision = [int]$Matches.revision
            Version = [int]$Matches.version
            Released = $Matches.released -replace '[^0-9]', ''
            Element = $row
        }
    }
    $packages | Sort-Object Cycle, Revision, Version, Released -Descending | Select-Object -First 1
}

function Start-AeroNavLogin($Link, $InvokePattern) {
    try {
        if ($Link.Current.IsEnabled) {
            $Link.GetCurrentPattern($InvokePattern).Invoke()
            return $true
        }
    } catch {
        # Edge may replace the link during navigation or not expose InvokePattern.
    }
    return $false
}

function Close-AeroNavWindow($Window) {
    if (-not $Window) { return }

    try {
        $Window.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close()
    } catch {
        Write-Verbose "Could not close the AeroNav window. $($_.Exception.Message)"
    }
}

function Get-AeroNavZipSnapshot($Folders) {
    $snapshot = @{}
    foreach ($file in Get-ChildItem -LiteralPath $Folders -Filter '*.zip' -File -ErrorAction SilentlyContinue) {
        $snapshot[$file.FullName] = "$($file.Length):$($file.LastWriteTimeUtc.Ticks)"
    }
    return $snapshot
}

function Find-AeroNavZip($Folders, [string]$Pattern, $Before = @{}) {
    Get-ChildItem -LiteralPath $Folders -Filter '*.zip' -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -match $Pattern -and $Before[$_.FullName] -ne "$($_.Length):$($_.LastWriteTimeUtc.Ticks)" -and
                (Test-AeroNavZip $_.FullName)
        }
}

function Save-AeroNavZip($File, $PackageDirectory, $Filename) {
    $destination = Join-Path $PackageDirectory $Filename
    if ($File -ne $destination -and -not (Test-AeroNavZip $destination)) {
        Move-Item -LiteralPath $File -Destination $destination -Force -ErrorAction Stop
    }
}

function Get-ManualAeroNavArchive($Fir, $PackageDirectory, $PageUri, $Label, $MinimumCycle) {
    if ([Console]::IsInputRedirected) { throw 'Microsoft Edge was not found. Download the package manually and enter its ZIP filename.' }

    $before = Get-AeroNavZipSnapshot $PackageDirectory
    Write-HostClean "Microsoft Edge was not found. In your browser, open $PageUri and download the latest $Fir $Label ZIP into $PackageDirectory.`nPress any key once the ZIP is saved." -ForegroundColor Yellow
    [void][Console]::ReadKey($true)

    $labelPattern = $Label -replace '-', '[-_ ]'
    $prefix = if ($Fir -eq 'EXCXO') { '(?:EXCXO[-_ ])?' } else { "$Fir[-_ ]" }
    $pattern = "^${prefix}${labelPattern}[_ -](?<released>\d{14})-(?<airac>\d{6})-(?<version>\d{1,4})(?: \(\d+\))?\.zip$"
    $packages = @(Find-AeroNavZip $PackageDirectory $pattern $before | Where-Object {
        $_.Name -match $pattern -and [int]$Matches.airac.Substring(0, 4) -ge $MinimumCycle
    })
    if ($packages.Count -eq 0) { throw "No new, compatible $Fir $Label ZIP was found in $PackageDirectory. Check that the download finished and was saved there." }
    if ($packages.Count -gt 1) { throw "More than one new $Fir ZIP was found. Start over and enter the filename you want to use." }

    $package = $packages[0]
    $null = $package.Name -match $pattern
    $filename = '{0}-{1}_{2}-{3}-{4:D4}.zip' -f $Fir, $Label, $Matches.released, $Matches.airac, [int]$Matches.version
    Save-AeroNavZip $package.FullName $PackageDirectory $filename
    Write-HostClean "Using $filename." -PaddingLines 0
    return $filename
}

function Get-AeroNavArchive {
    param([string]$Fir, [string]$PackageDirectory, [int]$MinimumCycle)

    $PackageDirectory = (Resolve-Path -LiteralPath $PackageDirectory -ErrorAction Stop).Path
    if (-not (Test-Path -LiteralPath $PackageDirectory -PathType Container)) { throw 'The package directory must be a folder.' }
    $page = if ($Fir -eq 'EXCXO') { 'EXCXO' } else { 'EDXX' }
    $pageUri = "https://files.aero-nav.com/$page"
    $label = Get-AeroNavLabel $Fir
    $labelPattern = $label -replace '-', '[-_ ]'
    $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
    if (-not (Test-Path -LiteralPath $edge -PathType Leaf)) { $edge = "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe" }
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
    if (-not (Test-Path -LiteralPath $edge -PathType Leaf)) {
        return (Get-ManualAeroNavArchive $Fir $PackageDirectory $pageUri $label $MinimumCycle)
    }

    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes -ErrorAction Stop
    $automation = [Windows.Automation.AutomationElement]
    $root = $automation::RootElement
    $children = [Windows.Automation.TreeScope]::Children
    $descendants = [Windows.Automation.TreeScope]::Descendants
    $edgeWindow = [Windows.Automation.PropertyCondition]::new($automation::ClassNameProperty, 'Chrome_WidgetWin_1')
    $documentType = [Windows.Automation.PropertyCondition]::new($automation::ControlTypeProperty, [Windows.Automation.ControlType]::Document)
    $rowType = [Windows.Automation.PropertyCondition]::new($automation::ControlTypeProperty, [Windows.Automation.ControlType]::DataItem)
    $textType = [Windows.Automation.PropertyCondition]::new($automation::ControlTypeProperty, [Windows.Automation.ControlType]::Text)
    $packageHeading = [Windows.Automation.PropertyCondition]::new($automation::NameProperty, 'AIRAC Packages')
    $zipName = [Windows.Automation.PropertyCondition]::new($automation::NameProperty, 'zip', [Windows.Automation.PropertyConditionFlags]::IgnoreCase)
    $loginName = [Windows.Automation.PropertyCondition]::new($automation::NameProperty, 'Login with VATSIM/Navigraph')
    $invokePattern = [Windows.Automation.InvokePattern]::Pattern
    $oldWindows = @($root.FindAll($children, $edgeWindow) | ForEach-Object { $_.Current.NativeWindowHandle })
    Start-Process -FilePath $edge -ArgumentList '--new-window', $pageUri -WindowStyle Normal -ErrorAction Stop

    Write-HostClean "Checking AeroNav for the latest $Fir $label package ..."
    $deadline = [datetime]::UtcNow.AddMinutes(5)
    $newWindowDeadline = [datetime]::UtcNow.AddSeconds(5)
    $openedWindow = $null
    $zip = $null
    $checkedFilename = $null
    $loginWindow = $null
    do {
        Start-Sleep -Milliseconds 750
        try {
            $edgeProcesses = @(Get-Process -Name msedge -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id)
            $windows = $root.FindAll($children, $edgeWindow) | Where-Object { $_.Current.ProcessId -in $edgeProcesses } |
                Sort-Object { $_.Current.NativeWindowHandle -in $oldWindows }
            $document = foreach ($window in $windows) {
                # Stay in the same window while VATSIM or Navigraph redirects back to AeroNav.
                if ($loginWindow -and $window.Current.NativeWindowHandle -ne $loginWindow) { continue }
                $isNewWindow = $window.Current.NativeWindowHandle -notin $oldWindows
                if (-not $isNewWindow -and [datetime]::UtcNow -lt $newWindowDeadline) { continue }
                $doc = $window.FindAll($descendants, $documentType) | Where-Object {
                    $_.Current.Name -like "$page *" -or
                        ($window.Current.Name -like "$page *" -and $_.FindFirst($descendants, $packageHeading))
                } | Select-Object -First 1
                if ($doc) {
                    if ($isNewWindow) { $openedWindow = $window }
                    $doc
                    break
                }
            }
            if (-not $document) { continue }
            $package = Select-AeroNavPackage $Fir $labelPattern ($document.FindAll($descendants, $rowType)) $rowType $textType
            if (-not $package) { continue }
            if ($package.Cycle -lt $MinimumCycle) { throw "AIRAC $($package.Cycle) is older than the minimum supported AIRAC $MinimumCycle." }

            $airac = '{0:D4}{1:D2}' -f $package.Cycle, $package.Revision
            $version = '{0:D4}' -f $package.Version
            $filename = "$Fir-${label}_$($package.Released)-$airac-$version.zip"
            $releasePattern = "$labelPattern[_ -]$($package.Released)-$airac-"
            if ($filename -ne $checkedFilename) {
                $cached = Find-AeroNavZip $PackageDirectory "^$Fir[-_ ]$releasePattern$version\.zip$" | Select-Object -First 1
                if ($cached) {
                    Write-HostClean "Using the latest $Fir ZIP already in packagedir ($($cached.Name))." -PaddingLines 0
                    Close-AeroNavWindow $openedWindow
                    return $cached.Name
                }
                $checkedFilename = $filename
            }
            $login = $document.FindFirst($descendants, $loginName)
            if ($login) {
                if ($loginWindow) { continue }
                $loginWindow = $window.Current.NativeWindowHandle
                if ($isNewWindow -and (Start-AeroNavLogin $login $invokePattern)) {
                    Write-HostClean 'Complete any sign-in or consent prompts in Edge. The download will resume automatically.' -PaddingLines 0
                } else {
                    Write-HostClean 'Click "Login with VATSIM/Navigraph" in Edge to continue.' -PaddingLines 0
                }
                continue
            }
            foreach ($control in $package.Element.FindAll($descendants, $zipName)) {
                if ($control.Current.IsEnabled -and $control.TryGetCurrentPattern($invokePattern, [ref]$zip)) { break }
            }
        } catch [Windows.Automation.ElementNotAvailableException] {
            # The browser can replace its accessibility tree during sign-in.
            continue
        }
    } until ($zip -or [datetime]::UtcNow -ge $deadline)
    if (-not $zip) { throw "No clickable $Fir ZIP appeared in Edge within five minutes." }

    # Edge may save to Windows Downloads first. Keep the final ZIP in packagedir.
    $downloads = Get-ItemPropertyValue -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -Name '{374DE290-123F-4565-9164-39C4925E467B}' -ErrorAction Ignore
    if (-not $downloads) { $downloads = Join-Path $env:USERPROFILE 'Downloads' }
    $folders = @($PackageDirectory, [Environment]::ExpandEnvironmentVariables($downloads)) | Select-Object -Unique
    $pattern = "^(?:$Fir[-_ ])?${releasePattern}0*$($package.Version)(?: \(\d+\))?\.zip$"
    $before = Get-AeroNavZipSnapshot $folders

    Write-HostClean "Downloading $Fir AIRAC $($package.Cycle) version $($package.Version) in Edge. If prompted, save it in $PackageDirectory."
    $zip.Invoke()
    $deadline = [datetime]::UtcNow.AddMinutes(10)
    do {
        Start-Sleep -Seconds 1
        $download = Find-AeroNavZip $folders $pattern $before | Select-Object -First 1
    } until ($download -or [datetime]::UtcNow -ge $deadline)
    if (-not $download) { throw "No new $Fir ZIP was found. If Edge asks where to save it, choose $PackageDirectory." }

    Save-AeroNavZip $download.FullName $PackageDirectory $filename
    Write-HostClean "Downloaded $filename into $PackageDirectory." -PaddingLines 0
    Close-AeroNavWindow $openedWindow
    return $filename
}
function Test-AeroNavZip {
    param([string]$Path)

    try {
        $archive = [IO.Compression.ZipFile]::OpenRead($Path)
        try { $archive.Entries.Count -gt 0 } finally { $archive.Dispose() }
    } catch [IO.IOException], [IO.InvalidDataException] { $false }
}

# Match a complete literal key, including any embedded colons or tabs.
function Set-EuroScopeSettings([string]$Path, [hashtable]$Settings, [string]$Separator = ':', [switch]$ExistingOnly) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { Write-Warning "Settings file not found: $Path"; return }
    $lines = [Collections.Generic.List[string]]::new()
    $pending = $Settings.Clone()
    $keys = ($Settings.Keys | ForEach-Object { [regex]::Escape($_) }) -join '|'
    $pattern = "^($keys)" + [regex]::Escape($Separator)
    $original = @(Get-Content -LiteralPath $Path -ErrorAction Stop)
    foreach ($line in $original) {
        if ($line -notmatch $pattern) { $lines.Add($line); continue }
        $key = $Matches[1]
        if ($pending.ContainsKey($key)) { $lines.Add("$key$Separator$($pending[$key])"); $pending.Remove($key) }
    }
    if (!$ExistingOnly) {
        $index = $lines.LastIndexOf('END')
        if ($index -lt 0) { $index = $lines.Count }
        foreach ($key in $pending.Keys) { $lines.Insert($index, "$key$Separator$($pending[$key])") }
    }
    if (($original -join "`n") -cne ($lines -join "`n")) { Set-Content -LiteralPath $Path -Value $lines -ErrorAction Stop }
}

# HELPER FUNCTION FOR PLUGIN NO. DETERMINATION
function Add-EuroScopePluginEntry {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProfilePath,

        [Parameter(Mandatory = $true)]
        [string]$PluginDllPath
    )

    if (-not (Test-Path -LiteralPath $PluginDllPath -PathType Leaf)) {
        return
    }

    if (-not (Test-Path -LiteralPath $ProfilePath -PathType Leaf)) {
        Write-Warning "Profile file not found: $ProfilePath"
        return
    }

    $content = Get-Content $ProfilePath -ErrorAction Stop

    # Find all existing Plugin<number> entries, e.g. Plugins<TAB>Plugin8<TAB>...
    $existingNumbers = foreach ($line in $content) {
        if ($line -match '^Plugins\tPlugin(\d+)\t') {
            [int]$matches[1]
        }
    }

    $nextPluginNumber = if ($null -ne $existingNumbers) {
        ($existingNumbers | Measure-Object -Maximum).Maximum + 1
    } else {
        0
    }

    Add-Content -Path $ProfilePath -Value "`nPlugins`tPlugin$nextPluginNumber`t$PluginDllPath"
    Add-Content -Path $ProfilePath -Value "`nPlugins`tPlugin${nextPluginNumber}Display0`tStandard ES radar screen"
}

# SET PATH TO CONFIGURATION FILE
$configFile = Join-Path $origRoot 'config.txt'
$customScript = Join-Path $origRoot 'custom.ps1'
$customSample = Join-Path $origRoot 'custom-sample.ps1'

function Write-UpdaterDivider {
    Write-Host ("  " + ('-' * 73)) -ForegroundColor DarkGray
    Write-Host ''
}

function Write-UpdaterHeader($Title, $Before, $After) {
    Write-Host ("`n" * 30) -NoNewline
    $welcomeTitle = '  EUROSCOPE AIRAC UPDATER'
    Write-Host ($welcomeTitle.PadRight(73 - $scriptversion.Length) + "$scriptversion  ") -ForegroundColor White -BackgroundColor DarkBlue -NoNewline
    Write-Host ''
    Write-Host '  brought to you by twitch.tv/malanquerido'
    Write-Host ''
    Write-UpdaterDivider
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-FileLine "  $Before " 'config.txt' $After
    Write-Host "  $configFile"
    Write-Host ''
}

function Write-UpdaterWarning([string]$Message) {
    Write-Host '  ' -NoNewline
    Write-Host '[!]' -ForegroundColor Black -BackgroundColor DarkYellow -NoNewline
    Write-Host " $Message"
}

function Write-FileLine($Before, $FileName, $After) {
    Write-Host $Before -NoNewline
    Write-Host " $FileName " -ForegroundColor Black -BackgroundColor Red -NoNewline
    Write-Host $After
}

function Show-SetupScreen {
    if ($firstRun) {
        Write-UpdaterHeader 'First-time setup' 'A new' ' has been created. Review the settings below.'
        Write-Host '  1. Check packagedir, esdocsdir, esappdir and backupdir.'
        Write-Host '  2. Set vatsimcid, realname, obscallsign and vatsimrating.'
        Write-Host '  3. Optionally adjust the default settings to your preferences.'
        Write-Host ''
        Write-Host '  Set vatsimpasswd and hoppiecode to have them applied automatically.'
        Write-Host '  Otherwise, leave them blank and enter them manually in EuroScope.'
        Write-Host ''
        Write-UpdaterWarning 'Credentials in config.txt are stored in plain text.'
    } else {
        Write-UpdaterHeader 'Check config.txt' 'Correct the following settings in' ' before continuing.'
        if ($addedMessage) { Write-Host "  $addedMessage" -ForegroundColor Yellow }
        foreach ($issue in $issues) { Write-Host "  - $issue" }
        Write-Host ''
        Write-UpdaterWarning 'No AIRAC files were changed.'
    }
    Write-Host ''
    Write-Host '  Save your changes and double-click run.bat again.'
    Write-Host ''
    Write-UpdaterDivider
}

# Configuration must be ready before any network request or installation.
$firstRun = !(Test-Path -LiteralPath $configFile -ErrorAction Stop)
if ($firstRun) {
    [IO.File]::WriteAllText($configFile, $defaultConfig + [Environment]::NewLine, [Text.Encoding]::UTF8)
    Show-SetupScreen
    exit 43
}

# Preserve user comments, unknown keys and the order of existing settings.
$lines = [Collections.Generic.List[string]]::new()
# Notepad may save UTF-8 without a BOM. Fall back to the Windows code page for older files.
try {
    $lines.AddRange([IO.File]::ReadAllLines($configFile, [Text.UTF8Encoding]::new($false, $true)))
} catch [Text.DecoderFallbackException] {
    $lines.AddRange([IO.File]::ReadAllLines($configFile, [Text.Encoding]::Default))
}
$config = @{}
$issues = [Collections.Generic.List[string]]::new()
$lineNumber = 0
foreach ($line in $lines) {
    $lineNumber++
    if ($line -match '^\s*(#|$)') { continue }
    if ($line -notmatch '^\s*([^#=\s]+)\s*=(.*)$') {
        $issues.Add("Line $lineNumber - expected a setting in the form name=value.")
        continue
    }
    $key = $Matches[1]
    # Only a whitespace-separated # starts an inline comment. Passwords may contain # or =.
    $value = ($Matches[2] -replace '\s+#.*$', '').Trim()
    if ($config.ContainsKey($key)) { $issues.Add("Line $lineNumber - duplicate setting. Keep one entry per setting.") }
    $config[$key] = $value
}

# Walk the template in order. Insert after the preceding key or section heading.
$position = 0
$addedMessage = $null
$added = [Collections.Generic.List[string]]::new()
foreach ($templateLine in ($defaultConfig -split '\r?\n')) {
    if (!$templateLine) { continue }
    $header = $templateLine.StartsWith('#')
    if ($header) {
        $pattern = '^\s*' + [regex]::Escape($templateLine) + '\s*$'
    } else {
        $key, $raw = $templateLine -split '=', 2
        $pattern = '^\s*' + [regex]::Escape($key) + '\s*='
    }
    $index = 0
    while ($index -lt $lines.Count -and $lines[$index] -notmatch $pattern) { $index++ }
    if ($index -lt $lines.Count) {
        $position = $index + 1
    } elseif (!$header) {
        $lines.Insert($position, $templateLine)
        $position++
        $added.Add($key)
        $config[$key] = ($raw -replace '\s+#.*$', '').Trim()
    }
}
if ($added.Count -and $issues.Count) {
    $issues.Add("Missing settings: $($added -join ', '). Fix the file format first, then restart to add them.")
} elseif ($added.Count) {
    # Stage beside the original so a failed write cannot truncate the user's file.
    $stagedConfig = Join-Path $origRoot ([guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllLines($stagedConfig, $lines.ToArray(), [Text.Encoding]::UTF8)
        [IO.File]::Replace($stagedConfig, $configFile, [NullString]::Value)
    } finally {
        if ([IO.File]::Exists($stagedConfig)) { [IO.File]::Delete($stagedConfig) }
    }
    $addedMessage = "Missing settings added to config.txt with defaults: $($added -join ', ')."
}

foreach ($option in 'autoupdate','usesubdirs','usecustomfiles','delpackage','startes') {
    if ($config[$option] -notmatch '^[YN]$') { $issues.Add("$option - enter Y or N.") }
    else { $config[$option] = $config[$option].ToUpperInvariant() }
}
foreach ($key in 'packagedir','esdocsdir','esappdir','customfilesdir') {
    if ($key -eq 'customfilesdir' -and $config.usecustomfiles -ne 'Y') { continue }
    if (![IO.Directory]::Exists($config[$key])) { $issues.Add("$key - enter an existing folder.") }
}
if ($config.startes -eq 'Y' -and [IO.Directory]::Exists($config.esappdir) -and
    ![IO.File]::Exists((Join-Path $config.esappdir 'EuroScope.exe'))) {
    $issues.Add('esappdir - choose the folder containing EuroScope.exe.')
}
try {
    $backupPath = [IO.Path]::GetFullPath($config.backupdir)
    $docsPath = if ($config.esdocsdir) { [IO.Path]::GetFullPath($config.esdocsdir) }
    $rootPath = [IO.Path]::GetPathRoot($config.backupdir)
    if (!$rootPath -or ([IO.Path]::DirectorySeparatorChar -eq '\' -and $rootPath.Length -lt 3) -or
        $backupPath -eq [IO.Path]::GetPathRoot($backupPath) -or [IO.File]::Exists($backupPath) -or
        ($docsPath -and $backupPath.TrimEnd('\','/') -eq $docsPath.TrimEnd('\','/'))) {
        throw 'Invalid backup path'
    }
} catch {
    $issues.Add('backupdir - enter a full backup folder path different from esdocsdir.')
}
if ($config.frsscturl) {
    $url = $null
    if (![uri]::TryCreate($config.frsscturl, [UriKind]::Absolute, [ref]$url) -or
        $url.Scheme -notin 'http','https' -or $url.AbsolutePath -notlike '*.zip') {
        $issues.Add('frsscturl - enter an HTTP(S) ZIP URL or leave it blank.')
    }
}
if ($config.vatsimcid -notmatch '^[1-9][0-9]*$') { $issues.Add('vatsimcid - enter your numeric VATSIM ID.') }
if (!$config.realname -or $config.realname -match '^YOUR[- ]?NAME$') { $issues.Add('realname - enter your name.') }
if ($config.obscallsign -eq 'XX_OBS' -or $config.obscallsign -notmatch '^[A-Z0-9]+(_[A-Z0-9]+)*_OBS$') {
    $issues.Add('obscallsign - enter your observer callsign ending in _OBS.')
}
# LastSession uses zero-based EuroScope indices. Slot 5 is unused.
$ratings = @{ S1='1'; S2='2'; S3='3'; C1='4'; C3='6' }
if ($ratings.ContainsKey($config.vatsimrating)) {
    $config.vatsimrating = $ratings[$config.vatsimrating]
} elseif ($config.vatsimrating -notmatch '^([1-46-9]|10|11)$') {
    $issues.Add('vatsimrating - enter S1 (1), S2 (2), S3 (3), C1 (4) or C3 (6).')
}
if ($config.defaultserver -notmatch '^\S+$') { $issues.Add('defaultserver - enter AUTOMATIC or a server name.') }
if ($config.vatsimpasswd -eq 'PASSWORD') { $issues.Add('vatsimpasswd - replace the placeholder or leave blank.') }
if ($config.hoppiecode -eq 'YOUR-HOPPIE-CODE') { $issues.Add('hoppiecode - replace the placeholder or leave blank.') }
if ($issues.Count) {
    Show-SetupScreen
    exit 43
}
if ($addedMessage) { Write-Host $addedMessage -ForegroundColor Yellow }

# UPDATE THIS SCRIPT BEFORE STARTING THE AIRAC UPDATE
if ($config.autoupdate -eq 'Y') {
    $updateDirectory = $null
    try {
        $repository = 'malanquerido/euroscope-airac-updater'
        $releaseUrl = "https://api.github.com/repos/$repository/releases/latest"
        $release = Invoke-RestMethod -Uri $releaseUrl -UseBasicParsing -UserAgent 'EuroScope-AIRAC-Updater' -TimeoutSec 10 -ErrorAction Stop
        $latestVersion = $release.tag_name
        if ($release.draft -or $release.prerelease -or $latestVersion -isnot [string] -or
            $latestVersion -cnotmatch '^v[0-9]{8}-[0-9]+\z') {
            throw 'Invalid GitHub release or version tag.'
        }

        # Compare date and revision numerically, including transitions like -9 to -10.
        $published = [version]($latestVersion.Substring(1).Replace('-', '.'))
        $installed = [version]($scriptversion.Substring(1).Replace('-', '.'))
        if ($published -gt $installed) {
            $assetName = 'euroscope-airac-updater.zip'
            $assets = @($release.assets | Where-Object { $_.name -ceq $assetName })
            $downloadUrl = "https://github.com/$repository/releases/download/$latestVersion/$assetName"
            if ($assets.Count -ne 1 -or $assets[0].browser_download_url -cne $downloadUrl -or
                $assets[0].digest -notmatch '^sha256:[0-9a-f]{64}\z') {
                throw 'Missing or invalid GitHub release ZIP or SHA-256 digest.'
            }
            Write-HostClean "Updating the EuroScope AIRAC updater from $scriptversion to $latestVersion ..." -PaddingLines 0
            $updateDirectory = Join-Path $origRoot ([guid]::NewGuid().ToString())
            $updateZip = Join-Path $updateDirectory 'update.zip'
            $stagedScript = Join-Path $updateDirectory 'update.ps1'
            $stagedSample = Join-Path $updateDirectory 'custom-sample.ps1'
            $sampleBackup = Join-Path $updateDirectory 'custom-sample.backup.ps1'
            New-Item -ItemType Directory -Path $updateDirectory -ErrorAction Stop | Out-Null
            Invoke-WebRequest -Uri $downloadUrl -UseBasicParsing -TimeoutSec 30 -OutFile $updateZip -ErrorAction Stop

            $hash = (Get-FileHash -LiteralPath $updateZip -Algorithm SHA256 -ErrorAction Stop).Hash
            if ("sha256:$hash" -ne $assets[0].digest) {
                throw 'The downloaded ZIP does not match the GitHub SHA-256 digest.'
            }

            Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
            $archive = [IO.Compression.ZipFile]::OpenRead($updateZip)
            try {
                $scriptEntry = $archive.GetEntry('update.ps1')
                $sampleEntry = $archive.GetEntry('custom-sample.ps1')
                if (-not $scriptEntry -or -not $sampleEntry) {
                    throw 'The updater ZIP must contain update.ps1 and custom-sample.ps1.'
                }
                [IO.Compression.ZipFileExtensions]::ExtractToFile($scriptEntry, $stagedScript)
                [IO.Compression.ZipFileExtensions]::ExtractToFile($sampleEntry, $stagedSample)
            } finally { $archive.Dispose() }

            $parseErrors = $null
            $parsedScript = [System.Management.Automation.Language.Parser]::ParseFile($stagedScript, [ref]$null, [ref]$parseErrors)
            if ($parseErrors -or $parsedScript.Extent.Text -notmatch ('(?im)^\s*\$scriptversion\s*=\s*["'']' + [regex]::Escape($latestVersion) + '["'']')) {
                throw 'The downloaded updater is invalid or does not match the advertised version.'
            }
            $null = [System.Management.Automation.Language.Parser]::ParseFile($stagedSample, [ref]$null, [ref]$parseErrors)
            if ($parseErrors) { throw 'The downloaded custom preferences sample is invalid.' }

            if (Test-Path -LiteralPath $customSample) {
                [IO.File]::Replace($stagedSample, $customSample, $sampleBackup)
            } else {
                [IO.File]::Move($stagedSample, $customSample)
            }

            try {
                [IO.File]::Replace($stagedScript, (Join-Path $origRoot 'update.ps1'), [NullString]::Value)
            } catch {
                # Restore the previous sample if installing the updater fails.
                if (Test-Path -LiteralPath $sampleBackup) {
                    [IO.File]::Replace($sampleBackup, $customSample, [NullString]::Value)
                } else {
                    [IO.File]::Delete($customSample)
                }
                throw
            }
            Remove-Item -LiteralPath $sampleBackup -Force -ErrorAction SilentlyContinue
            Write-HostClean "Updater installed. Restarting with $latestVersion ..." -PaddingLines 0
            exit 42 # Tell the launcher to run the replacement.
        }
    } catch {
        Write-Warning "Self-update failed. Continuing with $scriptversion. $($_.Exception.Message)"
        if ($updateDirectory -and (Test-Path -LiteralPath $sampleBackup)) {
            Write-Warning "The previous custom preferences sample is backed up at $sampleBackup."
        }
    } finally {
        if ($updateDirectory) {
            Remove-Item -LiteralPath $updateZip, $stagedScript, $stagedSample -Force -ErrorAction SilentlyContinue
            if (-not (Get-ChildItem -LiteralPath $updateDirectory -Force -ErrorAction SilentlyContinue)) {
                Remove-Item -LiteralPath $updateDirectory -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

# SET NEEDED VARIABLES from the validated configuration only.
$packagedir = $config.packagedir
$esdocsdir = $config.esdocsdir
$esappdir = $config.esappdir
$backupdir = $config.backupdir
$customfilesdir = $config.customfilesdir
$frsscturl = $config.frsscturl
$vatsimcid = $config.vatsimcid
$vatsimpasswd = $config.vatsimpasswd
$vatsimrating = $config.vatsimrating
$defaultserver = $config.defaultserver
$obscallsign = $config.obscallsign
$realname = $config.realname
$hoppiecode = $config.hoppiecode
$usesubdirs = $config.usesubdirs
$usecustomfiles = $config.usecustomfiles
$delpackage = $config.delpackage
$startes = $config.startes

# CHECK IF EUROSCOPE IS RUNNING AND INSTALLATION DIRECTORIES EXIST
if (Get-Process 'euroscope' -ErrorAction SilentlyContinue) { Stop-UpdateWithError 'EuroScope seems to be running. Please close before updating your AIRAC.' }
if (!(Test-Path -LiteralPath $esdocsdir)) { Stop-UpdateWithError 'EuroScope Documents directory not found. Please specify the directory in config.txt.' }
if (!(Test-Path -LiteralPath $esappdir)) { Stop-UpdateWithError 'EuroScope Application directory not found. Please specify the directory in config.txt.' }
if ($usecustomfiles -eq "Y" -and !(Test-Path -LiteralPath $customfilesdir)) { Stop-UpdateWithError 'Custom files directory not found. Please specify the directory in config.txt or disable custom files.' }

# WELCOME SCREEN AND PROMPT FOR THE LATEST PACKAGE FILENAME OR FIR TO DOWNLOAD
Write-UpdaterHeader 'AIRAC update' 'This update uses the settings saved in' '.'
Write-Host '  This script backs up your existing AIRAC files, installs the newest'
Write-Host '  package, and applies your EuroScope settings.'
Write-Host '  Changes to config.txt take effect the next time you run the updater.'
Write-Host ''
Write-FileLine '  For further profile and plugin tweaks, also see ' 'custom-sample.ps1' '.'
Write-FileLine '  Copy it to ' 'custom.ps1' ' beside run.bat and edit it to suit your setup.'
Write-Host ''
Write-UpdaterWarning 'EuroScope MUST NOT be started before the update is completed.'
Write-Host ''
Write-UpdaterDivider
$packagename = Read-Host -Prompt "Enter a ZIP filename or a FIR to update (EDGG, EDMM, EDWW, EDXX, EXCXO).`n> "
$packagename = "$packagename".Trim()

# ACQUIRE THE PACKAGE BEFORE MODIFYING THE EUROSCOPE INSTALLATION
if (@('EDGG', 'EDMM', 'EDWW', 'EDXX', 'EXCXO') -contains $packagename) {
    try {
        $packagename = Get-AeroNavArchive $packagename.ToUpperInvariant() $packagedir $compatibleairac
    } catch {
        Stop-UpdateWithError "AeroNav download failed. $($_.Exception.Message)`nTo update from a local ZIP, save it in $packagedir and rerun the updater."
    }
    if (Get-Process 'euroscope' -ErrorAction SilentlyContinue) {
        Stop-UpdateWithError 'EuroScope is running. Close it and rerun the updater with the FIR or the downloaded ZIP filename.'
    }
}
$packagename = $packagename -replace '\.zip$', ''
if ($packagename.Length -lt 15 -or $packagename -notmatch '^[A-Z0-9]{4}' -or
    $packagename -match '[\\/:*?]' -or $packagename.Substring($packagename.Length-11, 4) -notmatch '^[0-9]{4}$') {
    Stop-UpdateWithError "Your input '$packagename' was invalid. Please try again."
}
$packagefile = Join-Path $packagedir "$packagename.zip"

# GET FIR AND AIRAC FROM PACKAGE NAME
if (($packagename).Substring(0, 5) -Eq "EXCXO") {
	$packagefir = "EXCXO"
} else {
	$packagefir = ($packagename).Substring(0, 4)
}
$packageairac = ($packagename).Substring($packagename.Length-11, 4)

# Check the package and both paths before touching existing files.
if (!(Test-Path -LiteralPath $packagefile -PathType Leaf)) { Stop-UpdateWithError 'Package not found. Please download manually from https://files.aero-nav.com or check spelling.' }
Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
if (!(Test-AeroNavZip $packagefile)) { Stop-UpdateWithError 'The package ZIP is empty or unreadable. Download it again.' }
if ($packageairac -lt $compatibleairac) { Stop-UpdateWithError "AIRAC $packageairac is not compatible. Please download the latest package from https://files.aero-nav.com." }
$error.Clear()

# Keep backup and package paths separate in both folder layouts.
$filter = if ($usesubdirs -eq 'Y') { $packagefir } else { "$packagefir*" }
function Test-PackagePath($Parent, $Path) {
    $prefix = Join-Path $Parent $packagefir
    if ($usesubdirs -eq 'Y') {
        $prefix += [IO.Path]::DirectorySeparatorChar
        $Path += [IO.Path]::DirectorySeparatorChar
    }
    return $Path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}
if ((Test-PackagePath $docsPath $backupPath) -or (Test-PackagePath $backupPath $docsPath)) {
    Stop-UpdateWithError 'Check backupdir and esdocsdir in config.txt. Keep backups outside the package being updated.'
}

# Never remove the input archive as part of a package or backup cleanup.
if ((Test-PackagePath $docsPath $packagefile) -or (Test-PackagePath $backupPath $packagefile)) {
    Stop-UpdateWithError 'Move the ZIP outside the package and backup folders and check packagedir.'
}

# Stop on backup errors before removing any installed files.
$current = @(Get-ChildItem -LiteralPath $docsPath -Filter $filter -Force -ErrorAction Stop)
if ($current.Count) {
    Write-HostClean 'Creating backup ...'
    [IO.Directory]::CreateDirectory($backupPath) | Out-Null
    $previous = @(Get-ChildItem -LiteralPath $backupPath -Filter $filter -Force -ErrorAction Stop)
    if ($previous.Count) { Remove-Item -LiteralPath $previous.FullName -Recurse -Force -ErrorAction Stop }
    Copy-Item -LiteralPath $current.FullName -Destination $backupPath -Recurse -Force -ErrorAction Stop
    Write-HostClean 'Deleting old package files ...'
    Remove-Item -LiteralPath $current.FullName -Recurse -Force -ErrorAction Stop
}
if ($usesubdirs -eq 'Y') { $esdocsdir = Join-Path $docsPath $packagefir }

# EXTRACT THE LATEST PACKAGE TO ES DIRECTORY
Write-HostClean "Extracting package ..."
Expand-Archive -LiteralPath $packagefile -DestinationPath $esdocsdir -Force -ErrorAction Stop

# RENAME PROFILE FILES TO MATCH FIR PREFIX, IF NO SUBDIRECTORIES ARE USED
if ($usesubdirs -ne "Y") {
	Write-HostClean "Renaming profile files (if applicable) ..."; Start-Sleep -Seconds 1
    switch ($packagefir) {
        'EDMM' {
            Rename-Item -LiteralPath "$esdocsdir\iCAS2.prf" -NewName "EDMM FIR - Muenchen iCAS2.prf"
            Rename-Item -LiteralPath "$esdocsdir\TWR_PHX_DAY.prf" -NewName "EDMM FIR - TWR PHX Day.prf"
            Rename-Item -LiteralPath "$esdocsdir\TWR_PHX_NIGHT.prf" -NewName "EDMM FIR - TWR PHX Night.prf"
        }
        'EDXX'  { Rename-Item -LiteralPath "$esdocsdir\FIS.prf" -NewName "EDXX FIS.prf" }
        'EXCXO' { Rename-Item -LiteralPath "$esdocsdir\OCA vNAATTS.prf" -NewName "EXCXO FSS - OCA.prf" }
    }
}

# CHANGE PROFILES: OBSERVER CALLSIGN
Write-HostClean "Setting observer callsign ..."
Get-ChildItem "$esdocsdir\$packagefir\Settings" -Include *Profil*.txt -Recurse | ForEach-Object { (Get-Content $_) -Replace 'PROFILE:.+_OBS:',"PROFILE:${obscallsign}:" | Set-Content $_ }

# CHANGE PROFILES: SET VATSIM CREDENTIALS
Write-HostClean "Setting VCCS and LastSession data ..."
$profileFilter = if ($usesubdirs -eq 'Y') { '*.prf' } else { "$packagefir*.prf" }
$profiles = Get-ChildItem -LiteralPath $esdocsdir -Filter $profileFilter -File
$session = @{
    "LastSession`tcallsign" = $obscallsign
    "LastSession`trealname" = $realname
    "LastSession`tcertificate" = $vatsimcid
    "LastSession`tpassword" = $vatsimpasswd
    "LastSession`trating" = $vatsimrating
    "LastSession`tserver" = $defaultserver
    "LastSession`ttovatsim" = 1
}
foreach ($file in $profiles) {
    $values = $session.Clone()
    if (Select-String -LiteralPath $file.FullName -Pattern "^TeamSpeakVccs`tTs3NickName`tYOUR ID$" -Quiet) {
        $values["TeamSpeakVccs`tTs3NickName"] = $vatsimcid
    }
    Set-EuroScopeSettings $file.FullName $values -Separator "`t"
}

# EDMM ships templates. Leave them intact and write only the active file.
Write-HostClean "Setting HOPPIE code ..."
Get-ChildItem -LiteralPath "$esdocsdir\$packagefir\Plugins" -File -Recurse |
    Where-Object { $_.Name -eq 'TopSkyCPDLChoppieCode.txt' -or ($hoppiecode -and $_.Name -eq 'TopSkyCPDLChoppieCode.template.txt') } |
    ForEach-Object { $hoppiecode | Set-Content -LiteralPath (Join-Path $_.DirectoryName 'TopSkyCPDLChoppieCode.txt') }

# TO BE IMPLEMENTED IN FUTURE: AUTO-ADD SECOND SWEATBOX SERVER TO ipaddr.txt
# sweatbox-2.vatsim.net Sweatbox2 in ipaddr.txt

# ADD ATISTYPE TO ATISMAKER URL TO EDGG PACKAGE
if ($packagefir -eq 'EDGG') {
    # Only update active profiles and settings. The data folder can contain backups.
    $atisFiles = @($profiles) + @(Get-ChildItem -LiteralPath "$esdocsdir\EDGG\Settings" -Filter 'General.txt' -File -Recurse)
    foreach ($file in $atisFiles) {
        if (!(Select-String -LiteralPath $file.FullName -SimpleMatch '&depfreq=' -Quiet)) { continue }
        (Get-Content -LiteralPath $file.FullName) -replace '(?:&atistype=[^&\s]*)*&depfreq=', '&atistype=&depfreq=' |
            Set-Content -LiteralPath $file.FullName
    }
}

# RUN LOCAL CUSTOM PREFERENCES IF PRESENT
if (Test-Path -LiteralPath $customScript -PathType Leaf) {
    Write-HostClean "Setting custom preferences ..."
    Start-Sleep -Seconds 1
    # Keep passing arguments for older custom scripts that declare parameters.
    & $customScript -esdocsdir $esdocsdir -packagename $packagename
}

# ROUTINE FOR FRSSCT IF FIR WITHIN GERMANY (ED)
if ($frsscturl -and ($packagefir.StartsWith('ED','CurrentCultureIgnoreCase'))) {
	# CREATE FRSSCT DIRECTORY TO AVOID INTERFERENCE
	$frssctdir = Join-Path $esdocsdir "_Update_FRSsct"
	New-Item -ItemType Directory -Path "$frssctdir"
	# DOWNLOAD FRSSCT ZIP
	Write-HostClean "Downloading FRSSCT package ..."; Invoke-WebRequest -Uri $frsscturl -UseBasicParsing -OutFile "$frssctdir\FRS_sct.zip"
	# EXTRACT PACKAGE TO FRSSCT DIRECTORY
	Write-HostClean "Extracting FRSSCT package ..."
	Expand-Archive -LiteralPath "$frssctdir\FRS_sct.zip" -DestinationPath $frssctdir -Force -ErrorAction Stop
	
	# MOVE SPECIFIC FILES TO $esdocsdir
    $frssctfiles = Get-ChildItem -Path "$frssctdir" -Filter "$packagefir*" -File
    foreach ($frssctfile in $frssctfiles) {
        Move-Item -Path $frssctfile.FullName -Destination (Join-Path -Path $esdocsdir -ChildPath $frssctfile.Name) -Force
    }
	# COPY ASR FILE (TO BE IMPLEMENTED BY FRIESENFLIEGER)
	if (Test-Path -Path "$frssctdir\RADIO.asr") { Copy-Item -Path "$frssctdir\RADIO.asr" -Destination "$esdocsdir\$packagefir\ASR\RADIO.asr" }
	# DELETE FRSSCT DIRECTORY
	Write-HostClean "Removing temporary FRSSCT files ..."; Remove-Item $frssctdir -Recurse -Force
	# DISPLAY FRS SCT ADDONS
	if ($packagename.contains("EDXX")) { # FOR EDXX PACKAGE
		(Get-Content "$esdocsdir\EDXX\ASR\FIS.asr") `
			-Replace 'SHOWC:1', `
"Geo:FRS-EDBH Groundlayout:
Geo:FRS-EDBO Groundlayout:
Geo:FRS-EDEL Groundlayout:
Geo:FRS-EDCG Groundlayout:
Geo:FRS-EDHB Groundlayout:
Geo:FRS-EDHP Groundlayout:
Geo:FRS-EDKB Groundlayout:
Geo:FRS-EDLR Groundlayout:
Geo:FRS-EDOA Groundlayout:
Geo:FRS-EDOI Groundlayout:
Geo:FRS-EDQC Groundlayout:
Geo:FRS-EDQM Groundlayout:
Geo:FRS-EDVI Groundlayout:
Geo:FRS-EDVW Groundlayout:
Geo:FRS-EDWC Groundlayout:
Geo:FRS-EDWE Groundlayout:
Geo:FRS-EDWG Groundlayout:
Geo:FRS-EDWI Groundlayout:
Geo:FRS-EDWJ Groundlayout:
Geo:FRS-EDWL Groundlayout:
Geo:FRS-EDWQ Groundlayout:
Geo:FRS-EDWR Groundlayout:
Geo:FRS-EDWS Groundlayout:
Geo:FRS-EDWY Groundlayout:
Geo:FRS-EDWZ Groundlayout:
Geo:FRS-EDXB Groundlayout:
Geo:FRS-EDXH Groundlayout:
Geo:FRS-EDXM Groundlayout:
Geo:FRS-EDXO Groundlayout:
Geo:FRS-EDXP Groundlayout:
Geo:FRS-EDXY Groundlayout:
Regions:FRS-EDAB Groundlayout:polygon
Regions:FRS-EDBH Groundlayout:polygon
Regions:FRS-EDBO Groundlayout:polygon
Regions:FRS-EDCG Groundlayout:polygon
Regions:FRS-EDHB Groundlayout:polygon
Regions:FRS-EDHP Groundlayout:polygon
Regions:FRS-EDKB Groundlayout:polygon
Regions:FRS-EDLR Groundlayout:polygon
Regions:FRS-EDOA Groundlayout:polygon
Regions:FRS-EDOI Groundlayout:polygon
Regions:FRS-EDQC Groundlayout:polygon
Regions:FRS-EDQM Groundlayout:polygon
Regions:FRS-EDTY Groundlayout:polygon
Regions:FRS-EDVI Groundlayout:polygon
Regions:FRS-EDVW Groundlayout:polygon
Regions:FRS-EDWC Groundlayout:polygon
Regions:FRS-EDWE Groundlayout:polygon
Regions:FRS-EDWG Groundlayout:polygon
Regions:FRS-EDWI Groundlayout:polygon
Regions:FRS-EDWJ Groundlayout:polygon
Regions:FRS-EDWL Groundlayout:polygon
Regions:FRS-EDWQ Groundlayout:polygon
Regions:FRS-EDWR Groundlayout:polygon
Regions:FRS-EDWS Groundlayout:polygon
Regions:FRS-EDWY Groundlayout:polygon
Regions:FRS-EDWZ Groundlayout:polygon
Regions:FRS-EDXB Groundlayout:polygon
Regions:FRS-EDXH Groundlayout:polygon
Regions:FRS-EDXM Groundlayout:polygon
Regions:FRS-EDXO Groundlayout:polygon
Regions:FRS-EDXP Groundlayout:polygon
Regions:FRS-EDXY Groundlayout:polygon
Sids:FRS-EDKB VFR 11/29 1150ft:
Sids:FRS-EDQC VFR 12/30 2400ft:
Sids:FRS-EDWG VFR 09/27 800ft:
Sids:FRS-EDXO VFR 07/25S 1000ft:
SHOWC:1" `
			| Set-Content "$esdocsdir\EDXX\ASR\FIS.asr"
	}
}

# COPY CUSTOM FILES
if ($usecustomfiles -eq "Y") { Write-HostClean "Copying custom files ..."; Start-Sleep -Seconds 1
	if ($usesubdirs -eq "Y") {
		Copy-Item -Path "$customfilesdir\*" -Destination (Split-Path $esdocsdir -Parent) -Recurse -Force
	} else {
		Copy-Item -Path "$customfilesdir\*" -Destination $esdocsdir -Recurse -Force
	}
}

# REMOVE ARCHIVE
if ($delpackage -eq "Y" -and $Error.Count -eq 0) { Write-HostClean "Removing package ..."; Remove-Item -LiteralPath $packagefile -Force }

# CLEANUP TEMP COPY IF RUNNING FROM TEMP
Write-HostClean "Removing temporary files ..."
if ($PSCommandPath -eq $localCopy -and (Test-Path $localCopy)) {
    Remove-Item $localCopy -Force -ErrorAction SilentlyContinue
}

# FINISH MESSAGE
if ($error.count -Gt 0) {
    Stop-UpdateWithError "CAUTION: $($error.count) ERROR(S) DURING INSTALL DETECTED!`n`nPlease scroll up to identify the errors. For help, visit https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729"
}
if ($startes -Eq "Y") {
    Write-HostClean "Update successful. Starting EuroScope ..."
    Start-Process "$esappdir\EuroScope.exe" -ErrorAction Stop
    exit
}
Write-HostClean "You may close this window now."
;
