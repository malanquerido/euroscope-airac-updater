# Changelog

Based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions use the release date and a sequential revision (vYYYYMMDD-N).

## [Unreleased]

### Added

- Press Enter during setup or configuration errors to open config.txt in Notepad and exit, or Esc to edit manually.
- A controller rating is required. Replace the placeholder `0` even in existing configurations. Enter S1, S2, S3, C1 or C3, or the corresponding EuroScope profile number.
- First-run setup creates config.txt and stops with editing instructions. Later runs report missing and invalid settings together and insert missing options in template order.
- Development guidelines, a roadmap, issue forms and a pull request template.
- Matching setup, configuration error and FIR selection screens with screenshots in both READMEs.

### Fixed

- Removed a repeated word and made filename highlighting consistent on the welcome screen.

### Changed

- Show the active config.txt path on all three startup screens. Align generated comments and explain required fields, rating codes and optional credentials.
- Exclude local backups/ directories from version control.
- Run CI on pull requests and main pushes. Run release tests and publishing separately on version tags.
- Restrict automated publishing to owner-triggered release tags on commits from main.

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

[Unreleased]: https://github.com/malanquerido/euroscope-airac-updater/compare/v20261218-47...HEAD
[v20261218-47]: https://github.com/malanquerido/euroscope-airac-updater/releases/tag/v20261218-47
