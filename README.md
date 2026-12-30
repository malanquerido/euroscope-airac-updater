# EuroScope AIRAC Updater

**English** · [Deutsch](README.de.md)

Install a fresh AeroNav package each AIRAC cycle without re-entering your VATSIM details, observer callsign or Hoppie code. This Windows PowerShell script backs up the previous package and reapplies the settings you configure. To keep other changes, define them in your own files or PowerShell script.

![EuroScope AIRAC Updater asking for a ZIP filename or FIR (EDGG, EDMM, EDWW, EDXX or EXCXO)](docs/images/airac-prompt.png)

<details>
<summary>First run · Set up config.txt</summary>

![The updater creates config.txt and explains which paths and personal settings to check](docs/images/airac-first-run.png)

</details>
<details>
<summary>Configuration errors · See what to correct</summary>

![The updater restores realname and lists five settings to correct before restarting](docs/images/airac-config-errors.png)

</details>

## First-time setup

1. Close EuroScope and make a separate backup of your EuroScope data. The updater replaces previous backups for the same package. Keep EuroScope closed until the update finishes.
2. [Download the updater ZIP](https://github.com/malanquerido/euroscope-airac-updater/releases/latest/download/euroscope-airac-updater.zip). Extract all three files together into a writable folder outside your EuroScope data folder.
3. Double-click `run.bat`. The updater creates `config.txt` beside it. Press **Enter** to open it in Notepad or **Esc** to use your preferred editor. The updater closes either way. Leave `update.ps1` unchanged.
4. Replace the [four placeholders](#settings-in-configtxt) with your details and check the preset paths. Edit only the value after the equals sign. You can leave the comment starting with `#` in place.
5. Save the file and run `run.bat` again. If the updater lists errors, press **Enter** to open the file or **Esc** to exit and edit it yourself. Save your corrections and restart the updater.

## Update an AIRAC package

With EuroScope closed, run `run.bat` and enter one of the following at the prompt.

- Enter `EDGG`, `EDMM`, `EDWW`, `EDXX` (FIS) or `EXCXO` (vNAAATS) to look for a package on AeroNav. The updater clicks **Login with VATSIM/Navigraph** once in the Edge window it opens. If prompted, sign in or confirm access in Edge. If the link stays visible, click it manually. The download continues automatically when you return to AeroNav.
- If you already downloaded a package from [AeroNav](https://files.aero-nav.com/), put the ZIP in `packagedir` and enter its original filename.

Repeat this step each cycle.

## Settings in config.txt

Each startup screen shows the path to the active `config.txt`. Changes take effect on the next launch. The updater adds missing entries and preserves existing values and comments, so older comments may be out of date.

**Upgrading an existing installation?** Keep `config.txt` and `custom.ps1`. Replace rating `0` or `5` with your actual rating. Clear the old `PASSWORD` and `YOUR-HOPPIE-CODE` placeholders or enter your own values.

### Required fields

Replace all four placeholders. For example, `vatsimrating=C3` and `vatsimrating=6` are equivalent.

| Setting | Placeholder | Example | Description |
| --- | --- | --- | --- |
| `vatsimcid` | `0000000` | `1234567` | Required numeric VATSIM ID |
| `realname` | `YourName` | `Max Müller` | Required real name |
| `obscallsign` | `XX_OBS` | `MM_OBS` | Required observer callsign ending in _OBS |
| `vatsimrating` | `0` | `C3` | Required rating or number (S1=1, S2=2, S3=3, C1=4, C3=6) |

### Paths and server

Keep the defaults if they match your setup. The updater fills in the full Windows paths.

- The `packagedir`, `esdocsdir` and `esappdir` folders must exist.
- With `startes=Y`, the `esappdir` folder must contain `EuroScope.exe`.
- The updater creates `backupdir` if needed. Use a dedicated folder outside the package being updated.
- The `customfilesdir` folder only needs to exist when `usecustomfiles=Y`.
- Keep `defaultserver` set to `AUTOMATIC` or enter a server name without spaces.

| Setting | Default | Description |
| --- | --- | --- |
| `packagedir` | `%USERPROFILE%\Downloads` | Folder for downloaded ZIP packages |
| `esdocsdir` | `%USERPROFILE%\AppData\Roaming\EuroScope` | EuroScope data folder |
| `esappdir` | `%ProgramFiles(x86)%\EuroScope` | Folder containing EuroScope.exe |
| `backupdir` | `%USERPROFILE%\AppData\Roaming\EuroScope\_Backups` | Full backup path, different from esdocsdir |
| `customfilesdir` | `%USERPROFILE%\AppData\Roaming\EuroScope\_Custom` | Source folder when usecustomfiles=Y |
| `defaultserver` | `AUTOMATIC` | VATSIM server name or AUTOMATIC |

### Optional fields

You can leave all three fields blank and enter your password and Hoppie code manually in EuroScope. For vatger packages, `frsscturl` accepts an HTTP or HTTPS link to the ZIP file.

| Setting | Default | Description |
| --- | --- | --- |
| `vatsimpasswd` | empty | Optional password, stored in plain text |
| `hoppiecode` | empty | Optional Hoppie code, stored in plain text |
| `frsscturl` | empty | Optional URL for FRS_SCT.zip |

**Keep your configuration private.** The password and Hoppie code are stored in plain text. Never upload `config.txt` or include credentials or personal paths in screenshots or bug reports.

### Switches

Use `Y` to enable a feature or `N` to disable it. Keep the preset value if you do not want to change it.

| Setting | Default | Description |
| --- | --- | --- |
| `autoupdate` | `Y` | Update this script from GitHub Releases (Y/N) |
| `usesubdirs` | `Y` | Use a separate folder for each package (Y/N) |
| `usecustomfiles` | `N` | Copy files from customfilesdir (Y/N) |
| `delpackage` | `N` | Delete the ZIP after installation (Y/N) |
| `startes` | `Y` | Start EuroScope after a successful update (Y/N) |

## GitHub self-updates

Starting with `v20261218-47`, the updater checks the latest stable [GitHub release](https://github.com/malanquerido/euroscope-airac-updater/releases) when automatic updates are enabled. It verifies the ZIP against GitHub's SHA-256 digest before replacing `update.ps1` and `custom-sample.ps1` and restarting. If the check fails, the current version continues.

Older versions still check benhofer.de. To switch manually, extract the latest release’s `euroscope-airac-updater.zip` asset into your updater folder once. Keep your existing `config.txt` and `custom.ps1`. The GitHub source archives have a different folder layout.

## Optional customizations

- **Files** — Set `usecustomfiles=Y` and place your files under `customfilesdir`, matching the package folder structure. They overwrite matching files during updates.
- **PowerShell** — Review `custom-sample.ps1` for examples such as monitor selection, list positions and plugin entries for vStrips or RDF for TrackAudio. Copy only the code you want into `custom.ps1` beside `run.bat`. The updater executes that file automatically. Some sample settings are already active, and self-updates can replace the sample.

In `custom.ps1`, `Set-EuroScopeSettings` updates `key:value` entries and inserts missing keys before `END` or at the end of the file. Use `-Separator "="` for TopSky or a tab for profiles. Add `-ExistingOnly` to skip missing keys.

The sample sets the CDM window position for Langen, Bremen and their PHX profiles. In EDGG PHX, it expands WeatherReader and places the controller list below it. The updater copies custom files **after** running `custom.ps1`, so a matching file takes precedence.

Review the scripts before use. If something goes wrong, share the package name and redacted error message in the [vatger discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).

## Project links

[Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Issues](https://github.com/malanquerido/euroscope-airac-updater/issues)
