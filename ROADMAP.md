# Roadmap

The goal is to make each AIRAC update easy to repeat while keeping personal EuroScope settings intact.

## Supported AeroNav packages

The updater already supports the vatger packages **EDGG**, **EDMM** and **EDWW**, as well as **EXCXO**. We may add more AeroNav packages after checking their structure and testing with local controllers. Packages from other providers are outside the current scope.

## Development priorities

1. **Stabilize the PowerShell updater first.** Test that updates preserve personal settings across all four supported packages.
2. **Prototype a Windows GUI wrapper in the coming weeks.** Start with editing and saving common settings, then use them to run routine updates with one click. This is a target for prototype work. A public release date is still open.

## How the wrapper should work

PowerShell will continue to handle package discovery, validation, backups, installation and customization. Controllers can keep running the standalone script without installing the GUI.

The wrapper should load existing preferences from `config.txt`, let controllers edit selected settings and save them for future AIRAC cycles. For example, changing the observer callsign once should apply it on subsequent updates, whether started from the GUI or the script. Saving preferences must preserve other settings and leave `custom.ps1` intact for advanced customizations.

The GUI should show progress and explain when a manual download or other action is needed. The GUI framework and distribution format remain open.

## Available today

The [PowerShell updater](README.md) supports automatic and manual AeroNav package downloads, backups and personal settings. [GitHub Releases](https://github.com/malanquerido/euroscope-airac-updater/releases) provide the updater ZIP and checksums. See the [changelog](CHANGELOG.md) for release history.

[Suggest a feature](https://github.com/malanquerido/euroscope-airac-updater/issues/new/choose) or join the [vatger discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).
