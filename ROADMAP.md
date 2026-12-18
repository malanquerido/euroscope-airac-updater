# Roadmap

My goal is to make each AIRAC update easy to repeat while keeping personal EuroScope settings intact.

## Completed

- **Package support.** The [PowerShell updater](README.md) supports the vatger packages **EDGG**, **EDMM**, **EDWW** and **EDXX** (FIS), as well as **EXCXO** (vNAAATS). Controllers can download a package through the updater or supply a local AeroNav ZIP.
- **Guided setup.** The updater creates `config.txt`, validates settings before updating and offers to open the file in Notepad.
- **Personal settings.** The script backs up the previous package, reapplies preferences from `config.txt` and runs optional customizations from `custom.ps1`.
- **GitHub migration.** Windows tests and release packaging run through GitHub Actions. The updater checks [GitHub Releases](https://github.com/malanquerido/euroscope-airac-updater/releases) for new versions and verifies the ZIP’s SHA-256 digest. See the [changelog](CHANGELOG.md) for release history.

## Current priorities

My current priority is to stabilize the standalone PowerShell updater across all four supported packages. A key test is to run two consecutive AIRAC updates and verify that the controller’s saved preferences and customizations still apply after the second update.

## Planned

I aim to prototype an optional Windows GUI wrapper in the coming weeks, after the stability work. There is no public release date yet.

- **Set up once.** Read existing preferences from `config.txt` and let controllers edit common settings. Changing the observer callsign once should apply it to future cycles, whether the next update starts from the GUI or the script.
- **Update with one click.** Reuse the saved settings for routine updates. Show progress and explain when a manual download or other action is needed.
- **Keep PowerShell at the core.** The wrapper will call the existing PowerShell logic for package discovery, validation, backups, installation and customization. The script will remain usable on its own. Saving settings in the GUI must preserve unrelated preferences and leave `custom.ps1` intact.

## Under consideration

These ideas are open for discussion. None has a scheduled release.

| Area | Ideas |
| --- | --- |
| Recovery | Guide users through restoring a backup or recovering from an interrupted update. |
| Configuration and privacy | Explore Windows Credential Manager for sensitive values. |
| Troubleshooting | Improve error messages and offer structured diagnostic logs that exclude credentials and personal information. |
| Package management | Detect installed AIRAC cycles, compare them with available versions and update multiple packages in one run. |
| AeroNav coverage | Evaluate additional packages with local controllers after reviewing each package’s structure. |
| Personalization | Manage optional plugins, support multiple EuroScope profiles and export non-sensitive preferences. |
| GUI and distribution | Evaluate C# and WPF for the wrapper, English and German controls, a portable executable, an optional installer and code signing. |
| Releases | Consider an opt-in beta channel and a future move to semantic versioning. |

## Out of scope

Packages from providers other than AeroNav are outside the current scope.

[Suggest a feature](https://github.com/malanquerido/euroscope-airac-updater/issues/new/choose) or join the [vatger discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).
