# Copy or rename this file to custom.ps1 beside run.bat to apply these preferences.
# update.ps1 provides $esdocsdir, $packagename, Set-EuroScopeSettings and Add-EuroScopePluginEntry.

# Optional VCCS mini control positions. Uncomment to move them to the upper bar.
# foreach ($file in $profiles) {
#     $x = if ($file.Name -like '*TWR*') { 1327 } else { 1529 }
#     Set-EuroScopeSettings $file.FullName @{ "TeamSpeakVccs`tTsVccsMiniControlX" = $x; "TeamSpeakVccs`tTsVccsMiniControlY" = 26 } -Separator "`t" -ExistingOnly
# }

# Adjust these monitor and window positions for your own display.
$screen = @{ m_ScreenNumber = 0; m_ScreenPosition = 6; m_ScreenMaximized = 0 }
$topSky = @{ Window_CPDLC_Current = '1,0,650'; Window_CPDLC_Setting = '1,368,650' }

# Langen, Bremen and their PHX day/night profiles load CDM.
$cdm = @{
    'CDM Plugin:CDMWindowPositionX' = 1413
    'CDM Plugin:CDMWindowPositionY' = 1313
    'CDM Plugin:CDMMinimized' = 0
}

if ($packagename -like 'EDGG*') {
    $settingsDir = Join-Path $esdocsdir 'EDGG\Settings'
    Get-ChildItem -LiteralPath $settingsDir -Filter General.txt -File -Recurse | ForEach-Object {
        Set-EuroScopeSettings $_.FullName @{ SET_SetActiveAptBySectors = 1 } -ExistingOnly
    }

    Set-EuroScopeSettings "$settingsDir\EDUU\Screen.txt" $screen
    Set-EuroScopeSettings "$settingsDir\EDYY\Screen.txt" $screen
    Set-EuroScopeSettings "$settingsDir\EDGG\Screen.txt" ($screen + @{
        m_MetarListX = 1431; m_MetarListY = 45
        m_ControllerListX = 1536; m_ControllerListY = 232
    })
    Set-EuroScopeSettings "$settingsDir\PHX\Screen.txt" ($screen + @{
        m_MetarListX = 1566; m_MetarListY = 716
        m_ControllerListX = 1565; m_ControllerListY = 137
    })

    Set-EuroScopeSettings "$settingsDir\EDGG\Plugins.txt" ($cdm + @{
        'TopSky plugin:ACList/Traffic Management List 1/m_X' = 0
        'TopSky plugin:ACList/Traffic Management List 1/m_Y' = 1005
        'TopSky plugin:ACList/Traffic Management List 2/m_X' = 368
        'TopSky plugin:ACList/Traffic Management List 2/m_Y' = 1005
    })
    Set-EuroScopeSettings "$settingsDir\PHX\Plugins.txt" ($cdm + @{
        'WeatherReader:BoxPositionGround' = '1566,45'
        'WeatherReader:BoxCollapsedGround' = 0
    })

    $plugins = Join-Path $esdocsdir 'EDGG\Plugins\Topsky'
    Set-EuroScopeSettings "$plugins\EDGG\TopSkySettings.txt" ($topSky + @{
        Window_QNHTL = '3,1422,974'; Window_CARD = '3,1350,1180'; Window_LFUNCFP = '3,1536,45'
    }) -Separator '=' -ExistingOnly
    $upper = @{
        Window_LFUNCFP = '3,1536,45'
        Window_CPDLC_Current = '1,1000,45'; Window_CPDLC_Setting = '1,1372,45'
    }
    Set-EuroScopeSettings "$plugins\EDUU\TopSkySettings.txt" ($upper + @{ Window_CARD = '3,1350,1180' }) -Separator '=' -ExistingOnly
    Set-EuroScopeSettings "$plugins\EDYY\TopSkySettings.txt" ($upper + @{ Window_CARD = '3,1350,1118' }) -Separator '=' -ExistingOnly
}

if ($packagename -like 'EDMM*') {
    foreach ($folder in 'iCAS2','TWR_PHX') {
        Set-EuroScopeSettings "$esdocsdir\EDMM\Settings\$folder\Screen.txt" ($screen + @{
            m_MetarListX = 1431; m_MetarListY = 45
            m_ControllerListX = 1574; m_ControllerListY = 45
        }) -ExistingOnly
    }
}

if ($packagename -like 'EDWW*') {
    $settingsDir = Join-Path $esdocsdir 'EDWW\Settings'
    $bremen = Join-Path $settingsDir 'Settings EDWW'
    $phx = Join-Path $settingsDir 'Settings PHX'
    Set-EuroScopeSettings "$settingsDir\Settings EDUU\SCREEN.txt" ($screen + @{
        m_ControllerListX = 1536; m_ControllerListY = 201
    }) -ExistingOnly
    Set-EuroScopeSettings "$settingsDir\Settings EDYY\SCREEN.txt" $screen -ExistingOnly
    Set-EuroScopeSettings "$bremen\SCREEN.txt" ($screen + @{
        m_MetarListX = 1416; m_MetarListY = 986
        m_ControllerListX = 1574; m_ControllerListY = 986
    }) -ExistingOnly
    Set-EuroScopeSettings "$phx\SCREEN.txt" ($screen + @{ m_MetarListX = 1328; m_MetarListY = 45 }) -ExistingOnly
    Set-EuroScopeSettings "$bremen\DEP.txt" @{ m_X = 652; m_Y = 45 } -ExistingOnly
    Set-EuroScopeSettings "$phx\DEP.txt" @{ m_X = 0; m_Y = 45 } -ExistingOnly
    Set-EuroScopeSettings "$phx\PLUGINS.txt" $cdm
    Set-EuroScopeSettings "$bremen\PLUGINS.txt" ($cdm + @{
        'TopSky plugin:ACList/SECTOR LIST/m_X' = 0
        'TopSky plugin:ACList/SECTOR LIST/m_Y' = 45
    })
    # The ADEP column number varies, so match the column by its contents.
    (Get-Content -LiteralPath "$bremen\PLUGINS.txt") `
        -Replace 'TopSky plugin:ACList\/SECTOR LIST\/m_Column_\d+:ADEP:\d+:\d+:\d+:\d+:\d{1}:1:TopSky plugin:TopSky plugin:','TopSky plugin:ACList/SECTOR LIST/m_Column_5:ADEP:5:1:10007:1001:0:0:TopSky plugin:TopSky plugin:' |
        Set-Content -LiteralPath "$bremen\PLUGINS.txt"

    Set-EuroScopeSettings "$esdocsdir\EDWW\Plugins\TOPSKY EDWW\TopSkySettings.txt" ($topSky + @{
        Window_MsgIn = '1,0,900'; Window_CARD = '3,1350,1180'
    }) -Separator '=' -ExistingOnly
    foreach ($mode in 'DAY','NIGHT') {
        Set-EuroScopeSettings "$esdocsdir\EDWW\Plugins\TOPSKY PHX $mode\TopSkySettings.txt" @{
            Window_CPDLC_Current = '1,0,650'; Window_CPDLC_Setting = '1,1372,45'
        } -Separator '=' -ExistingOnly
    }
}

if ($packagename -like 'EDXX*') {
    $settingsDir = Join-Path $esdocsdir 'EDXX\Settings'
    Set-EuroScopeSettings "$settingsDir\Screen.txt" ($screen + @{
        m_MetarListX = 1328; m_MetarListY = 45
        m_ControllerListX = 2337; m_ControllerListY = 45
    }) -ExistingOnly
    Set-EuroScopeSettings "$settingsDir\Plugins.txt" @{ 'TopSky plugin:ACList/Uncontrolled List 1/m_Y' = 45 } -ExistingOnly
    Set-EuroScopeSettings "$settingsDir\Symbology.txt" @{ 'Airports:name' = '11053224:3.5:0:0:1' } -ExistingOnly
    Set-EuroScopeSettings "$esdocsdir\EDXX\Plugins\TopSky\TopSkySettings.txt" @{
        Window_QNHTL = '3,1422,974'; Window_FlightPlanSelect = '3,500,45'
    } -Separator '=' -ExistingOnly
}

if ($packagename -like 'EXCXO*') {
    Set-EuroScopeSettings "$esdocsdir\EXCXO\Settings\Screen Layout.txt" @{
        m_ScreenNumber = 0; m_ScreenPosition = 9; m_ScreenMaximized = 0
        m_ControllerListX = 3281; m_ControllerListY = 45
    } -ExistingOnly
}

# CHANGE PROFILES: ADD CUSTOM PLUGINS (WORKS ONLY IF CUSTOM PLUGINS ARE INSTALLED GIVEN DIRECTORY)
# VSTRIPS: https://vstrips.co.uk/
# RDF FOR TRACKAUDIO: https://github.com/KingfuChan/RDF/releases/
if ($packagename.contains("EDWW")) {
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - Bremen.prf"        -PluginDllPath "$esdocsdir\EDWW\Plugins\RDF\RDFPlugin.dll"
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - Maastricht.prf"    -PluginDllPath "$esdocsdir\EDWW\Plugins\RDF\RDFPlugin.dll"
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - Rhein.prf"         -PluginDllPath "$esdocsdir\EDWW\Plugins\RDF\RDFPlugin.dll"
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - TWR PHX Day.prf"   -PluginDllPath "C:\Program Files (x86)\vStrips\vStripsESP.dll"
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDWW FIR - TWR PHX Night.prf" -PluginDllPath "C:\Program Files (x86)\vStrips\vStripsESP.dll"
}
if ($packagename.contains("EDGG")) {
	Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDGG FIR - TWR PHX Day.prf"   -PluginDllPath "C:\Program Files (x86)\vStrips\vStripsESP.dll"
    Add-EuroScopePluginEntry -ProfilePath "$esdocsdir\EDGG FIR - TWR PHX Night.prf" -PluginDllPath "C:\Program Files (x86)\vStrips\vStripsESP.dll"
}
