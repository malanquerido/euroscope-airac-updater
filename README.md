# EuroScope AIRAC Updater

**English** · [Deutsch](README.de.md)

Install a fresh AeroNav package each AIRAC cycle without re-entering your VATSIM details, observer callsign or Hoppie code. This Windows PowerShell script backs up the previous package and reapplies the settings you configure. To keep other changes, define them in your own files or PowerShell script.

![EuroScope AIRAC Updater asking for a ZIP filename or FIR (EDGG, EDMM, EDWW or EXCXO)](docs/images/airac-prompt.png)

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
4. Check the paths in the table and fill in the four required fields.
   - `vatsimcid` – your numeric VATSIM ID
   - `realname` – your real name
   - `obscallsign` – your observer callsign, e.g. `AB_OBS`
   - `vatsimrating` – abbreviation or EuroScope profile number (`S1=1`, `S2=2`, `S3=3`, `C1=4`, `C3=6`), e.g. `vatsimrating=C3` or `vatsimrating=6`
5. Adjust other options as needed. Leave `vatsimpasswd` and `hoppiecode` blank to enter them manually in EuroScope.
6. Save the file and run `run.bat` again. If the updater lists errors, press **Enter** to open the displayed file or **Esc** to exit and edit it yourself. Save your corrections and restart the updater.

| Setting | What to check |
| --- | --- |
| `esdocsdir` | Folder containing AIRAC data. The default is `%APPDATA%\EuroScope`. |
| `esappdir` | Folder containing the EuroScope application. |
| `packagedir` | Folder containing downloaded packages. Defaults to Downloads. |
| `backupdir` | Full path for backups. Choose a folder different from `esdocsdir`. |

Each startup screen shows the path to the active `config.txt`. Changes take effect on the next launch. The updater adds missing entries and preserves existing values and comments, so older comments may be out of date.

**Keep your configuration private.** The password and Hoppie code are stored in plain text. Never upload `config.txt` or include credentials or personal paths in screenshots or bug reports.

## Update an AIRAC package

With EuroScope closed, run `run.bat` and enter one of the following at the prompt.

- Enter `EDGG`, `EDMM`, `EDWW` or `EXCXO` to look for a package on AeroNav. Follow any prompts in Microsoft Edge.
- If you already downloaded a package from [AeroNav](https://files.aero-nav.com/), put the ZIP in `packagedir` and enter its original filename.

Repeat this step each cycle. New installations enable automatic updates of the script (`autoupdate=Y`). To turn them off, set `autoupdate=N` in `config.txt`. Existing settings are preserved.

## GitHub self-updates

Starting with `v20261218-47`, the updater checks the latest stable [GitHub release](https://github.com/malanquerido/euroscope-airac-updater/releases) when automatic updates are enabled. It verifies the ZIP against GitHub's SHA-256 digest before replacing `update.ps1` and `custom-sample.ps1` and restarting. If the check fails, the current version continues.

Older versions still check benhofer.de. To switch manually, extract the latest release’s `euroscope-airac-updater.zip` asset into your updater folder once. Keep your existing `config.txt` and `custom.ps1`. The GitHub source archives have a different folder layout.

## Optional customizations

- **Files** — Set `usecustomfiles=Y` and place your files under `customfilesdir`, matching the package folder structure. They overwrite matching files during updates.
- **PowerShell** — Review `custom-sample.ps1` for examples such as monitor selection, list positions and plugin entries for vStrips or RDF for TrackAudio. Copy only the code you want into `custom.ps1` beside `run.bat`. The updater executes that file automatically. Some sample settings are already active, and self-updates can replace the sample.

Review the scripts before use. If something goes wrong, share the package name and redacted error message in the [vatger discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).

## Project links

[Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Issues](https://github.com/malanquerido/euroscope-airac-updater/issues)
