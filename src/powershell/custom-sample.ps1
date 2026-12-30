# Copy or rename this file to custom.ps1 beside run.bat to apply these preferences.
# update.ps1 provides $esdocsdir, $packagename, Set-EuroScopeSettings and Add-EuroScopePluginEntry.

# CHANGE VCCS MINI SETTINGS IN PROFILES: MOVE TO UPPER BAR
# Get-ChildItem "$esdocsdir\" -Include *.prf -Recurse | ForEach-Object { (Get-Content $_) -Replace 'TsVccsMiniControlX.+',"TsVccsMiniControlX`t1529" -Replace 'TsVccsMiniControlY.+',"TsVccsMiniControlY`t26" | Set-Content $_ }
# Get-ChildItem "$esdocsdir\" -Include *TWR*.prf -Recurse | ForEach-Object { (Get-Content $_) -Replace 'TsVccsMiniControlX.+',"TsVccsMiniControlX`t1327" -Replace 'TsVccsMiniControlY.+',"TsVccsMiniControlY`t26" | Set-Content $_ }

# CHANGE GENERAL SETTINGS: SET ACTIVE AIRPORTS BY OWNED SECTORS
if ($packagename.contains("EDGG")) { # FOR EDGG PACKAGE
	Get-ChildItem "$esdocsdir\EDGG\Settings" -Include *_General.txt -Recurse | ForEach-Object { (Get-Content $_) -Replace 'SET_SetActiveAptBySectors:.{1}',"SET_SetActiveAptBySectors:1" | Set-Content $_ }
}

# Langen, Bremen and their PHX day/night profiles load CDM.
$cdm = @{
    'CDM Plugin:CDMWindowPositionX' = 1413
    'CDM Plugin:CDMWindowPositionY' = 1313
    'CDM Plugin:CDMMinimized' = 0
}

# CHANGE SCREEN SETTINGS: REPOSITION SOME LISTS AND CHANGE SCREEN NUMBER AND POSITION (THIS MAY BE IRRELEVANT FOR PEOPLE WITHOUT MULTIPLE MONITORS OR WIDESCREEN SETUP)
if ($packagename.contains("EDGG")) { # FOR EDGG PACKAGE
    $settingsDir = Join-Path $esdocsdir 'EDGG\Settings'
    $screen = @{ m_ScreenNumber = 0; m_ScreenPosition = 6; m_ScreenMaximized = 0 }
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

	(Get-Content "$esdocsdir\EDGG\Plugins\Topsky\EDGG\TopSkySettings.txt") `
		-Replace 'Window_QNHTL=\d{1},\d+,\d+',"Window_QNHTL=3,1422,974" `
		-Replace 'Window_CARD=\d{1},\d+,\d+',"Window_CARD=3,1350,1180" `
		-Replace 'Window_LFUNCFP=\d{1},\d+,\d+',"Window_LFUNCFP=3,1536,45" `
		-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,0,650" `
		-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,368,650" `
	| Set-Content "$esdocsdir\EDGG\Plugins\Topsky\EDGG\TopSkySettings.txt"

	(Get-Content "$esdocsdir\EDGG\Plugins\Topsky\EDUU\TopSkySettings.txt") `
		-Replace 'Window_CARD=\d{1},\d+,\d+',"Window_CARD=3,1350,1180" `
		-Replace 'Window_LFUNCFP=\d{1},\d+,\d+',"Window_LFUNCFP=3,1536,45" `
		-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,1000,45" `
		-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,1372,45" `
	| Set-Content "$esdocsdir\EDGG\Plugins\Topsky\EDUU\TopSkySettings.txt"

	(Get-Content "$esdocsdir\EDGG\Plugins\Topsky\EDYY\TopSkySettings.txt") `
		-Replace 'Window_CARD=\d{1},\d+,\d+',"Window_CARD=3,1350,1118" `
		-Replace 'Window_LFUNCFP=\d{1},\d+,\d+',"Window_LFUNCFP=3,1536,45" `
		-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,1000,45" `
		-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,1372,45" `
	| Set-Content "$esdocsdir\EDGG\Plugins\Topsky\EDYY\TopSkySettings.txt"
}
if ($packagename.contains("EDMM")) { # FOR EDMM PACKAGE
	(Get-Content "$esdocsdir\EDMM\Settings\iCAS2\Screen.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_MetarListX:\d+',"m_MetarListX:1431" `
		-Replace 'm_MetarListY:\d+',"m_MetarListY:45" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:1574" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:45" `
	| Set-Content "$esdocsdir\EDMM\Settings\iCAS2\Screen.txt"

	(Get-Content "$esdocsdir\EDMM\Settings\TWR_PHX\Screen.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_MetarListX:\d+',"m_MetarListX:1431" `
		-Replace 'm_MetarListY:\d+',"m_MetarListY:45" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:1574" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:45" `
	| Set-Content "$esdocsdir\EDMM\Settings\TWR_PHX\Screen.txt"
}
if ($packagename.contains("EDWW")) { # FOR EDWW PACKAGE
	(Get-Content "$esdocsdir\EDWW\Settings\Settings EDUU\SCREEN.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:1536" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:201" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings EDUU\SCREEN.txt"
	
	(Get-Content "$esdocsdir\EDWW\Settings\Settings EDWW\SCREEN.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_MetarListX:\d+',"m_MetarListX:1416" `
		-Replace 'm_MetarListY:\d+',"m_MetarListY:986" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:1574" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:986" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings EDWW\SCREEN.txt"

	(Get-Content "$esdocsdir\EDWW\Settings\Settings EDYY\SCREEN.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings EDYY\SCREEN.txt"

	(Get-Content "$esdocsdir\EDWW\Settings\Settings PHX\SCREEN.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_MetarListX:\d+',"m_MetarListX:1328" `
		-Replace 'm_MetarListY:\d+',"m_MetarListY:45" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings PHX\SCREEN.txt"

	(Get-Content "$esdocsdir\EDWW\Settings\Settings EDWW\DEP.txt") `
	-Replace 'm_X:\d+',"m_X:652" `
	-Replace 'm_Y:\d+',"m_Y:45" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings EDWW\DEP.txt"

	(Get-Content "$esdocsdir\EDWW\Settings\Settings EDWW\PLUGINS.txt") `
	-Replace 'TopSky plugin:ACList\/SECTOR LIST\/m_X:\d+',"TopSky plugin:ACList/SECTOR LIST/m_X:0" `
	-Replace 'TopSky plugin:ACList\/SECTOR LIST\/m_Y:\d+',"TopSky plugin:ACList/SECTOR LIST/m_Y:45" `
	-Replace 'TopSky plugin:ACList\/SECTOR LIST\/m_Column_\d+:ADEP:\d+:\d+:\d+:\d+:\d{1}:1:TopSky plugin:TopSky plugin:','TopSky plugin:ACList/SECTOR LIST/m_Column_5:ADEP:5:1:10007:1001:0:0:TopSky plugin:TopSky plugin:' `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings EDWW\PLUGINS.txt"
    Set-EuroScopeSettings "$esdocsdir\EDWW\Settings\Settings EDWW\PLUGINS.txt" $cdm
    Set-EuroScopeSettings "$esdocsdir\EDWW\Settings\Settings PHX\PLUGINS.txt" $cdm
	
	(Get-Content "$esdocsdir\EDWW\Settings\Settings PHX\DEP.txt") `
	-Replace 'm_X:\d+',"m_X:0" `
	-Replace 'm_Y:\d+',"m_Y:45" `
	| Set-Content "$esdocsdir\EDWW\Settings\Settings PHX\DEP.txt"

	(Get-Content "$esdocsdir\EDWW\Plugins\TOPSKY EDWW\TopSkySettings.txt") `
	-Replace 'Window_MsgIn=\d{1},\d+,\d+',"Window_MsgIn=1,0,900" `
	-Replace 'Window_CARD=\d{1},\d+,\d+',"Window_CARD=3,1350,1180" `
	-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,0,650" `
	-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,368,650" `
	| Set-Content "$esdocsdir\EDWW\Plugins\TOPSKY EDWW\TopSkySettings.txt"
	
	(Get-Content "$esdocsdir\EDWW\Plugins\TOPSKY PHX NIGHT\TopSkySettings.txt") `
	-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,0,650" `
	-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,1372,45" `
	| Set-Content "$esdocsdir\EDWW\Plugins\TOPSKY PHX NIGHT\TopSkySettings.txt"

	(Get-Content "$esdocsdir\EDWW\Plugins\TOPSKY PHX DAY\TopSkySettings.txt") `
	-Replace 'Window_CPDLC_Current=\d{1},\d+,\d+',"Window_CPDLC_Current=1,0,650" `
	-Replace 'Window_CPDLC_Setting=\d{1},\d+,\d+',"Window_CPDLC_Setting=1,1372,45" `
	| Set-Content "$esdocsdir\EDWW\Plugins\TOPSKY PHX DAY\TopSkySettings.txt"
}
if ($packagename.contains("EDXX")) { # FOR FIS PACKAGE
	(Get-Content "$esdocsdir\EDXX\Settings\Screen.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:6" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_MetarListX:\d+',"m_MetarListX:1328" `
		-Replace 'm_MetarListY:\d+',"m_MetarListY:45" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:2337" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:45" `
	| Set-Content "$esdocsdir\EDXX\Settings\Screen.txt"

	(Get-Content "$esdocsdir\EDXX\Settings\Plugins.txt") `
		-Replace 'TopSky plugin:ACList\/Uncontrolled List 1\/m_Y:\d+',"TopSky plugin:ACList/Uncontrolled List 1/m_Y:45" `
	| Set-Content "$esdocsdir\EDXX\Settings\Plugins.txt"

	(Get-Content "$esdocsdir\EDXX\Plugins\TopSky\TopSkySettings.txt") `
		-Replace 'Window_QNHTL=\d{1},\d+,\d+',"Window_QNHTL=3,1422,974" `
		-Replace 'Window_FlightPlanSelect=\d{1},\d+,\d+',"Window_FlightPlanSelect=3,500,45" `
	| Set-Content "$esdocsdir\EDXX\Plugins\TopSky\TopSkySettings.txt"
}
if ($packagename.contains("EXCXO")) { # FOR EXCXO PACKAGE
	(Get-Content "$esdocsdir\EXCXO\Settings\Screen Layout.txt") `
		-Replace 'm_ScreenNumber:\d{1}',"m_ScreenNumber:0" `
		-Replace 'm_ScreenPosition:\d{1}',"m_ScreenPosition:9" `
		-Replace 'm_ScreenMaximized:\d{1}',"m_ScreenMaximized:0" `
		-Replace 'm_ControllerListX:\d+',"m_ControllerListX:3281" `
		-Replace 'm_ControllerListY:\d+',"m_ControllerListY:45" `
	| Set-Content "$esdocsdir\EXCXO\Settings\Screen Layout.txt"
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

# CHANGE SYMBOLOGY: CHANGE AIRPORT NAME COLOR AND SIZE
if ($packagename.contains("EDXX")) { # FOR EDXX PACKAGE
	(Get-Content "$esdocsdir\EDXX\Settings\Symbology.txt") `
		-Replace 'Airports:name:.+',"Airports:name:11053224:3.5:0:0:1" `
	| Set-Content "$esdocsdir\EDXX\Settings\Symbology.txt"
}