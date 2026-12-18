# Roadmap

The goal is to make each AIRAC update easy to repeat while keeping personal EuroScope settings intact.

## Who we build for

Our current focus is VATSIM Germany controllers using AeroNav packages. We may expand to other AeroNav communities after checking how their packages are structured and testing with local controllers. Packages from other providers are outside the current scope.

## Two ways to update

- **PowerShell** — Keep the standalone script supported. Controllers who prefer the existing workflow should be able to keep using it without installing a graphical application.
- **Graphical interface** — Add an optional Windows interface so controllers can set up and run routine updates without editing PowerShell code.

## Proposed technical approach

Explore sharing the PowerShell update logic between the console and the graphical interface. Both could use the same package discovery, validation, backup, installation and settings routines. Each interface would collect user input and show progress and errors in its own way.

A small prototype could start with package selection. Given the same FIR or local ZIP, both interfaces should identify the same package and report the same validation result before changing any EuroScope files.

The interface design, handling of advanced customizations in the GUI and development sequence remain open. No delivery dates have been set.

## Available today

The [PowerShell updater](README.md) supports automatic and manual AeroNav package downloads, backups and personal settings. [GitHub Releases](https://github.com/malanquerido/euroscope-airac-updater/releases) provide the updater ZIP and checksums. See the [changelog](CHANGELOG.md) for release history.

[Suggest a feature](https://github.com/malanquerido/euroscope-airac-updater/issues/new/choose) or join the [VATSIM Germany discussion](https://board.vatsim-germany.org/threads/tool-powershell-script-fuer-airac-update-mit-erhaltung-eigener-einstellungen.69729/).
