# Roadmap

Completed items describe shipped functionality. Open items are proposals without delivery dates. Controller feedback helps set priorities.

## 1. GitHub migration

- [x] Publish the PowerShell source, English and German guides and a stable download link.
- [x] Use GitHub Releases for self-updates and verify SHA-256 digests.
- [x] Test on Windows and automate ZIP packaging and publication.
- [x] Document contributions and provide issue forms.
- [ ] Confirm migration of existing users before retiring the legacy download endpoints.

## 2. Stability and maintenance

- [ ] Expand regression tests for configuration migration, backups, restoration and interrupted updates.
- [ ] Validate configuration values and improve errors and diagnostic logging without exposing credentials.
- [ ] Evaluate Windows credential storage and test different Windows and OneDrive setups.
- [ ] Update deprecated GitHub Actions dependencies.

## 3. PowerShell improvements

- [ ] Separate configuration, package discovery, download and installation logic.
- [ ] Compare installed and available cycles and evaluate updating multiple packages together.
- [ ] Improve plugin management, guided setup and backup restoration.

## 4. Windows desktop application

- [ ] Evaluate C#, .NET and WPF with a reusable core and English and German interfaces.
- [ ] Prototype package selection, settings, progress reporting and backup restoration.
- [ ] Plan migration of config.txt and evaluate compatibility with custom.ps1. Maintain the PowerShell version during the transition.

## 5. Distribution

- [ ] Evaluate a portable executable, optional installer and code signing.
- [ ] Automate desktop builds, releases and self-updates with a migration path for script users.

## Further ideas

Additional FIRs, optional plugins, multiple profiles, export of non-sensitive preferences, a beta channel and semantic versioning.

[Suggest a feature](https://github.com/malanquerido/euroscope-airac-updater/issues/new/choose) or join the [VATSIM Germany discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).
