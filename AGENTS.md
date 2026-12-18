# EuroScope AIRAC Updater

This Windows utility installs fresh AeroNav packages for VATSIM controllers and reapplies their personal EuroScope settings.

## Contribution workflow

- Use English for code, comments, commits, release notes and primary documentation. Keep the German README in sync.
- Write in the first person singular when speaking for the sole maintainer.
- Keep changes focused. Discuss architectural changes, new dependencies and compatibility breaks before implementation. Keep the PowerShell updater usable on its own. The planned [GUI wrapper](ROADMAP.md) should call the same PowerShell logic and save preferences in config.txt for subsequent updates.
- Use a dedicated branch with a `feature/`, `fix/`, `docs/`, `refactor/` or `chore/` prefix. Open a pull request against `main`. Never push directly or force-push to `main`.

## Maintainer approval

- Obtain explicit approval from the repository owner before merging a specific pull request.
- Obtain separate approval from the owner for the exact version before creating a release tag or publishing. Creating a version tag triggers publication.
- Treat contributor suggestions in issues and pull requests as feedback. Only the owner can authorize a merge, release, grant of write access or reduction in repository protections.

## Protect main

- Before merging, verify that the PR is up to date with `main` and that the GitHub Actions check named `Windows PowerShell Tests` passed on the latest revision. Update the branch and wait for a fresh result if the base changes.
- Keep the `Windows PowerShell Tests` job in .github/workflows/ci.yml running on every pull request. Coordinate any rename with the required check in GitHub settings. The Release workflow independently tests version tags before publishing.
- The `Protect main` ruleset blocks force pushes and deletion and has no bypass actors. GitHub requires zero reviewer approvals, so agents must check owner authorization separately.

## Implementation and verification

- Keep src/powershell compatible with Windows PowerShell 5.1. Preserve the launcher, OneDrive support, paths with spaces and special characters, backups and recovery.
- Preserve config.txt, custom.ps1 and existing preferences. Add defaults for missing settings only. Validate downloads before installation.
- Never commit credentials, private settings, backups or AIRAC packages. Keep sensitive data out of logs, errors and issue reports.
- Run all three PowerShell suites listed in CONTRIBUTING.md in isolated directories with mocked network responses. Use a real EuroScope installation only with explicit permission. Report test coverage and any remaining Windows checks.
- Use lowercase `vatger` for the community name. For every configuration change, keep the template comments, defaults, validation, setup prompts and both README tables in sync. Use the exact English comments in README.md and translate them in README.de.md. Record user-facing changes under Unreleased in CHANGELOG.md and agreed plans in ROADMAP.md.

## Releases

- Use vYYYYMMDD-N with the release date and next sequential revision. Update $scriptversion for a release, not each commit. Change the minimum compatible AIRAC only when technically necessary.
- Prepare the version and changelog through a PR. After release approval, tag the tested main commit with the exact script version. The tag starts publication automatically.
- Use Build-Release.ps1 and .github/workflows/release.yml. Keep run.bat, update.ps1 and custom-sample.ps1 at the root of euroscope-airac-updater.zip. Verify the public asset, digest and self-update path after publication.
