# Contributing to EuroScope AIRAC Updater

Controllers and developers are welcome to report bugs, improve translations and propose features.

## Reports and suggestions

Search [existing issues](https://github.com/malanquerido/euroscope-airac-updater/issues) first. Reproduce bugs with the latest stable version if possible. Use the issue forms in English or German. Discuss substantial changes before writing code.

Never upload config.txt, private scripts, backups or credentials. Redact passwords, VATSIM details, Hoppie codes and personal paths in screenshots and logs.

## Development

1. Fork the repository, clone your fork and create a focused branch such as fix/package-detection. Contributors work in their forks without write access to this repository.
2. Use Windows PowerShell 5.1 and Git. Visual Studio Code with the PowerShell extension is optional.
3. Keep development separate from your live installation. On first launch, press Enter to edit the development copy of `config.txt` in Notepad. Set `autoupdate=N` before restarting to protect local edits. Use isolated test folders and backups.
4. Write code and comments in English. Use descriptive names, preserve existing preferences and handle errors with actionable messages. Avoid hardcoded user paths and new dependencies.
5. Add regression tests where practical. Run all three suites from the repository root.

```powershell
.\tests\Configuration.ps1
.\tests\Launcher.ps1
.\tests\SelfUpdate.ps1
```

## Configuration changes

Use the template in `src/powershell/update.ps1` as the reference for setting names, defaults and descriptions. Copy each comment into the English settings table and translate it in the German table. Check validation, existing configurations, setup messages, examples and screenshots when changing an option.

## Pull requests

Open an English pull request from your fork against main. Explain what changed, how you tested it and any migration steps. Update both READMEs and the Unreleased section of the [changelog](CHANGELOG.md) when relevant.

Before merging, the branch must be up to date with `main` and the GitHub Actions `Windows PowerShell Tests` check must pass. If GitHub shows that your branch is behind, update it and wait for the new test result. The separate Release workflow runs only on version tags.

The owner, malanquerido, controls merges and releases. Leave version increments and tags to the maintainer. A merged change can ship in a later release.
