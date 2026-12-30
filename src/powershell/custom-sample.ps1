# Copy this file to custom.ps1 beside run.bat and adapt the sections you use.
# update.ps1 provides $esdocsdir, $packagename, $profiles and both helper functions.
# Define each set of preferences first, then apply it to the relevant files.

# --- Shared preferences ------------------------------------------------------

# Use the same monitor and window state for all vatger profiles.
$screen = @{ m_ScreenNumber = 0; m_ScreenPosition = 6; m_ScreenMaximized = 0 }

# Place the METAR list at the same position in Langen and Munich.
$metar = @{ m_MetarListX = 1431; m_MetarListY = 45 }

# Keep CDM open at the same position in Langen, Bremen and their PHX profiles.
$cdm = @{
    'CDM Plugin:CDMWindowPositionX' = 1413
    'CDM Plugin:CDMWindowPositionY' = 1313
    'CDM Plugin:CDMMinimized' = 0
}

# Share the TopSky CPDLC and CARD window positions between Langen and Bremen.
$topSky = @{
    Window_CPDLC_Current = '1,0,650'
    Window_CPDLC_Setting = '1,368,650'
    Window_CARD = '3,1350,1180'
}

# Use the same vStrips installation for both PHX modes (https://vstrips.co.uk/).
$vStrips = 'C:\Program Files (x86)\vStrips\vStripsESP.dll'
$phxModes = 'Day','Night'

# Optional: uncomment this block to move the VCCS mini control to the upper bar.
# foreach ($file in $profiles) {
#     $x = if ($file.Name -like '*TWR*') { 1327 } else { 1529 }
#     $vccs = @{ "TeamSpeakVccs`tTsVccsMiniControlX" = $x; "TeamSpeakVccs`tTsVccsMiniControlY" = 26 }
#     Set-EuroScopeSettings $file.FullName $vccs -Separator "`t" -ExistingOnly
# }

# --- EDGG --------------------------------------------------------------------
if ($packagename -like 'EDGG*') {
    $settingsDir = Join-Path $esdocsdir 'EDGG\Settings'
    $plugins = Join-Path $esdocsdir 'EDGG\Plugins\Topsky'

    # Select active airports from the sectors you control.
    $airports = @{ SET_SetActiveAptBySectors = 1 }
    Get-ChildItem -LiteralPath $settingsDir -Filter General.txt -File -Recurse | ForEach-Object {
        Set-EuroScopeSettings $_.FullName $airports -ExistingOnly
    }

    # Apply the shared screen layout and position the Langen and PHX lists.
    $langenScreen = $screen + $metar + @{ m_ControllerListX = 1536; m_ControllerListY = 232 }
    $phxScreen = $screen + @{
        m_MetarListX = 1566; m_MetarListY = 716
        m_ControllerListX = 1565; m_ControllerListY = 137
    }
    Set-EuroScopeSettings "$settingsDir\EDUU\Screen.txt" $screen
    Set-EuroScopeSettings "$settingsDir\EDYY\Screen.txt" $screen
    Set-EuroScopeSettings "$settingsDir\EDGG\Screen.txt" $langenScreen
    Set-EuroScopeSettings "$settingsDir\PHX\Screen.txt" $phxScreen

    # Position both traffic management lists in Langen and expand WeatherReader above the PHX controller list.
    $langenPlugins = $cdm + @{
        'TopSky plugin:ACList/Traffic Management List 1/m_X' = 0
        'TopSky plugin:ACList/Traffic Management List 1/m_Y' = 1005
        'TopSky plugin:ACList/Traffic Management List 2/m_X' = 368
        'TopSky plugin:ACList/Traffic Management List 2/m_Y' = 1005
    }
    $phxPlugins = $cdm + @{
        'WeatherReader:BoxPositionGround' = '1566,45'
        'WeatherReader:BoxCollapsedGround' = 0
    }
    Set-EuroScopeSettings "$settingsDir\EDGG\Plugins.txt" $langenPlugins
    Set-EuroScopeSettings "$settingsDir\PHX\Plugins.txt" $phxPlugins

    # Position existing TopSky windows for Langen, Rhein and Maastricht.
    $flightPlan = @{ Window_LFUNCFP = '3,1536,45' }
    $langenTopSky = $topSky + $flightPlan + @{ Window_QNHTL = '3,1422,974' }
    $upper = $flightPlan + @{ Window_CPDLC_Current = '1,1000,45'; Window_CPDLC_Setting = '1,1372,45' }
    $rheinTopSky = $upper + @{ Window_CARD = $topSky.Window_CARD }
    $maastrichtTopSky = $upper + @{ Window_CARD = '3,1350,1118' }
    Set-EuroScopeSettings "$plugins\EDGG\TopSkySettings.txt" $langenTopSky -Separator '=' -ExistingOnly
    Set-EuroScopeSettings "$plugins\EDUU\TopSkySettings.txt" $rheinTopSky -Separator '=' -ExistingOnly
    Set-EuroScopeSettings "$plugins\EDYY\TopSkySettings.txt" $maastrichtTopSky -Separator '=' -ExistingOnly

    # Add vStrips to both tower profiles if installed.
    foreach ($mode in $phxModes) {
        Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDGG FIR - TWR PHX $mode.prf" -PluginDllPath $vStrips
    }
}

# --- EDMM --------------------------------------------------------------------
if ($packagename -like 'EDMM*') {
    $settingsDir = Join-Path $esdocsdir 'EDMM\Settings'

    # Align the METAR and controller lists in iCAS2 and both PHX modes.
    $munichScreen = $screen + $metar + @{ m_ControllerListX = 1574; m_ControllerListY = 45 }
    foreach ($folder in 'iCAS2','TWR_PHX') {
        Set-EuroScopeSettings "$settingsDir\$folder\Screen.txt" $munichScreen -ExistingOnly
    }
}

# --- EDWW --------------------------------------------------------------------
if ($packagename -like 'EDWW*') {
    $settingsDir = Join-Path $esdocsdir 'EDWW\Settings'
    $plugins = Join-Path $esdocsdir 'EDWW\Plugins'
    $bremen = Join-Path $settingsDir 'Settings EDWW'
    $phx = Join-Path $settingsDir 'Settings PHX'

    # Apply the shared screen layout and position each profile's lists.
    $rheinScreen = $screen + @{ m_ControllerListX = 1536; m_ControllerListY = 201 }
    $bremenScreen = $screen + @{
        m_MetarListX = 1416; m_MetarListY = 986
        m_ControllerListX = 1574; m_ControllerListY = 986
    }
    $phxScreen = $screen + @{ m_MetarListX = 1328; m_MetarListY = 45 }
    Set-EuroScopeSettings "$settingsDir\Settings EDUU\SCREEN.txt" $rheinScreen -ExistingOnly
    Set-EuroScopeSettings "$settingsDir\Settings EDYY\SCREEN.txt" $screen -ExistingOnly
    Set-EuroScopeSettings "$bremen\SCREEN.txt" $bremenScreen -ExistingOnly
    Set-EuroScopeSettings "$phx\SCREEN.txt" $phxScreen -ExistingOnly

    # Position the departure lists for Bremen and PHX.
    $bremenDep = @{ m_X = 652; m_Y = 45 }
    $phxDep = @{ m_X = 0; m_Y = 45 }
    Set-EuroScopeSettings "$bremen\DEP.txt" $bremenDep -ExistingOnly
    Set-EuroScopeSettings "$phx\DEP.txt" $phxDep -ExistingOnly

    # Restore CDM in both profiles and place the Bremen sector list at the top left.
    $bremenPlugins = $cdm + @{
        'TopSky plugin:ACList/SECTOR LIST/m_X' = 0
        'TopSky plugin:ACList/SECTOR LIST/m_Y' = 45
    }
    Set-EuroScopeSettings "$bremen\PLUGINS.txt" $bremenPlugins
    Set-EuroScopeSettings "$phx\PLUGINS.txt" $cdm

    # Find the Bremen departure-airport column by its contents because its number can vary.
    $adepPattern = 'TopSky plugin:ACList/SECTOR LIST/m_Column_\d+:ADEP:\d+:\d+:\d+:\d+:\d{1}:1:TopSky plugin:TopSky plugin:'
    $adepColumn = 'TopSky plugin:ACList/SECTOR LIST/m_Column_5:ADEP:5:1:10007:1001:0:0:TopSky plugin:TopSky plugin:'
    (Get-Content -LiteralPath "$bremen\PLUGINS.txt") -replace $adepPattern, $adepColumn |
        Set-Content -LiteralPath "$bremen\PLUGINS.txt"

    # Position existing TopSky windows for Bremen and both PHX modes.
    $bremenTopSky = $topSky + @{ Window_MsgIn = '1,0,900' }
    $phxTopSky = @{ Window_CPDLC_Current = '1,0,650'; Window_CPDLC_Setting = '1,1372,45' }
    Set-EuroScopeSettings "$plugins\TOPSKY EDWW\TopSkySettings.txt" $bremenTopSky -Separator '=' -ExistingOnly
    foreach ($mode in $phxModes) {
        Set-EuroScopeSettings "$plugins\TOPSKY PHX $($mode.ToUpperInvariant())\TopSkySettings.txt" $phxTopSky -Separator '=' -ExistingOnly
    }

    # Add RDF for TrackAudio to the three radar profiles if installed (https://github.com/KingfuChan/RDF/releases/).
    $rdf = Join-Path $plugins 'RDF\RDFPlugin.dll'
    foreach ($sector in 'Bremen','Maastricht','Rhein') {
        Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - $sector.prf" -PluginDllPath $rdf
    }

    # Add vStrips to both tower profiles if installed.
    foreach ($mode in $phxModes) {
        Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - TWR PHX $mode.prf" -PluginDllPath $vStrips
    }
}

# --- EDXX --------------------------------------------------------------------
if ($packagename -like 'EDXX*') {
    $settingsDir = Join-Path $esdocsdir 'EDXX\Settings'

    # Position the FIS METAR and controller lists.
    $fisScreen = $screen + @{
        m_MetarListX = 1328; m_MetarListY = 45
        m_ControllerListX = 2337; m_ControllerListY = 45
    }
    Set-EuroScopeSettings "$settingsDir\Screen.txt" $fisScreen -ExistingOnly

    # Move the first uncontrolled traffic list to the top of the screen.
    $fisPlugins = @{ 'TopSky plugin:ACList/Uncontrolled List 1/m_Y' = 45 }
    Set-EuroScopeSettings "$settingsDir\Plugins.txt" $fisPlugins -ExistingOnly

    # Set airport label color and size.
    $symbology = @{ 'Airports:name' = '11053224:3.5:0:0:1' }
    Set-EuroScopeSettings "$settingsDir\Symbology.txt" $symbology -ExistingOnly

    # Position the TopSky QNH and flight plan selection windows.
    $fisTopSky = @{ Window_QNHTL = '3,1422,974'; Window_FlightPlanSelect = '3,500,45' }
    Set-EuroScopeSettings "$esdocsdir\EDXX\Plugins\TopSky\TopSkySettings.txt" $fisTopSky -Separator '=' -ExistingOnly
}

# --- EXCXO -------------------------------------------------------------------
if ($packagename -like 'EXCXO*') {
    $settingsDir = Join-Path $esdocsdir 'EXCXO\Settings'

    # Use a separate oceanic screen layout and position the controller list.
    $oceanicScreen = @{
        m_ScreenNumber = 0; m_ScreenPosition = 9; m_ScreenMaximized = 0
        m_ControllerListX = 3281; m_ControllerListY = 45
    }
    Set-EuroScopeSettings "$settingsDir\Screen Layout.txt" $oceanicScreen -ExistingOnly
}
