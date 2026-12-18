# Changelog

Based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions use the release date and a sequential revision (vYYYYMMDD-N).

## [Unreleased]

## [v20261218-48] - 2026-12-18

### Added

- First launch creates `config.txt` beside `run.bat`. Press Enter to open it in Notepad or Esc to edit manually. Save and restart the updater.
- Setup lists configuration problems together before checking for updates or installing a package. Missing entries are inserted in template order while preserving existing preferences and comments.
- All three startup screens show the active configuration path. Both READMEs include screenshots and a reference for all 18 settings.

### Changed

- Enter a controller rating as S1, S2, S3, C1 or C3, or use the corresponding EuroScope number (1, 2, 3, 4 or 6). Profiles receive a numeric value.
- New configurations leave the password and Hoppie code blank. Both are optional and stored in plain text if supplied.
- Windows CI reports configuration, launcher and self-update results separately. Release tags run the same checks before publication.

### Fixed

- Apply the ATISMaker fix to current and older EDGG profile and settings filenames without modifying backups.
- Reject unreadable or empty ZIP archives before backup and keep the package ZIP if installation reports errors.
- Stop before removing installed files when a backup fails or the backup and package paths overlap.
- Use the validated configuration consistently, including the default for `usesubdirs`.

### Migration

Keep `config.txt` and `custom.ps1`. Check your CID, real name, observer callsign and rating. Replace rating `0` or unused `5` with your actual rating. Clear old `PASSWORD` and `YOUR-HOPPIE-CODE` placeholders or replace them with your own values.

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

[Unreleased]: https://github.com/malanquerido/euroscope-airac-updater/compare/v20261218-48...HEAD
[v20261218-48]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261218-48
[v20261218-47]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261218-47
