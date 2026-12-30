# Changelog

Based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions use the release date and a sequential revision (vYYYYMMDD-N).

## [Unreleased]

## [v20261230-49] - 2026-12-30

### Added

- Use `Set-EuroScopeSettings` for EuroScope, TopSky and profile settings in `custom.ps1`.
- Align CDM windows in EDGG and EDWW and place the EDGG PHX controller list below WeatherReader in the sample.

### Changed

- Group sample preferences by FIR and explain each settings block.
- Open the AeroNav sign-in link automatically in Edge and reuse existing sessions.

### Fixed

- Apply the sample’s active-airport preference to EDGG’s current `General.txt` files.

## [v20261218-48] - 2026-12-18

### Added

- First-run setup with a Notepad shortcut and a list of configuration issues.
- Automatic selection of the EDXX FIS package.
- Startup screenshots and a settings reference in both READMEs.

### Changed

- Accept S1, S2, S3, C1 and C3 or their numeric equivalents (1, 2, 3, 4 and 6).
- Leave the optional password and Hoppie code blank by default.
- Use one profile update routine for both folder layouts.
- Run separate Windows checks and test AeroNav selection for all five FIRs.

### Fixed

- Select EXCXO vNAAATS and update its profile in shared folders.
- Create active EDMM Hoppie files without overwriting templates.
- Update EDGG ATISMaker URLs without touching backups.
- Restore missing settings and respect the default for `usesubdirs`.
- Stop if paths overlap, a backup fails or the ZIP is empty or unreadable.
- Keep the package ZIP if installation reports errors.

### Removed

- Special profile renaming for BIRD and LPPO.

### Migration

Keep `config.txt` and `custom.ps1`. Check your CID, name, observer callsign and rating. Replace ratings `0` or `5` and clear or replace `PASSWORD` and `YOUR-HOPPIE-CODE`. Credentials are stored in plain text.

## [v20261218-47] - 2026-12-18

First public GitHub release.

### Added

- GitHub Releases integration with SHA-256 verification.
- Automated Windows PowerShell tests and release packaging.
- English and German documentation.

### Changed

- Enable automatic script updates for new installations while preserving existing preferences.
- Compare version numbers numerically to prevent downgrades.
- Organize source files under src/powershell.

### Removed

- Dependency on the legacy version file and download server for future self-updates.

### Migration

Install the release ZIP manually or use the transitional update if available on the previous server. Keep config.txt and custom.ps1.

## Earlier versions

The last known version before the GitHub migration was v20261205-46. See the [original forum discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/) for background.

[Unreleased]: https://github.com/malanquerido/euroscope-airac-updater/compare/v20261230-49...HEAD
[v20261230-49]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261230-49
[v20261218-48]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261218-48
[v20261218-47]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261218-47
