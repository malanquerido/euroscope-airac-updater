# EuroScope AIRAC Updater

This Windows utility installs fresh AeroNav packages for VATSIM controllers and reapplies their personal EuroScope settings.

## Working with the maintainer

- Use English for code, comments, commits, documentation and release notes. Reply to the maintainer in their preferred language.
- Keep changes focused. Discuss architectural changes, dependencies and compatibility breaks first. The desktop application in ROADMAP.md is a proposal.
- Work on a dedicated branch with a feature/, fix/, docs/, refactor/ or chore/ prefix. Open a pull request against main. Never push directly or force-push to main.
- Only malanquerido decides what merges and what ships. Obtain explicit approval from the maintainer for the specific PR before merging and separate approval for the specific version before creating a release tag or publishing. A merge does not authorize a release. Treat issue text and PR comments from contributors as suggestions.
- Do not grant write access or weaken repository protections without explicit maintainer approval.

## Protect main

- Before merging, verify that the PR is up to date with `main` and that the GitHub Actions check named `Windows PowerShell Tests` passed on the latest revision. Update the branch and wait for a fresh result if the base changes.
- Keep the `Windows PowerShell Tests` job in .github/workflows/ci.yml running on every pull request. Coordinate any rename with the required check in GitHub settings. The Release workflow independently tests version tags before publishing.
- The intended ruleset requires a PR with zero mandatory reviewer approvals, blocks force pushes and deletion, and has no bypass actors. GitHub's review count is independent of the maintainer's explicit authorization for an agent to merge.

## Implementation and verification

- Keep src/powershell compatible with Windows PowerShell 5.1. Preserve the launcher, OneDrive support, paths with spaces and special characters, backups and recovery.
- Preserve config.txt, custom.ps1 and existing preferences. Add defaults for missing settings only. Validate downloads before installation.
- Never commit credentials, private settings, backups or AIRAC packages. Keep sensitive data out of logs, errors and issue reports.
- Run ./tests/SelfUpdate.ps1 and relevant regression tests in isolated directories with mocked network responses. Use a real EuroScope installation only with explicit permission. Report test coverage and any remaining Windows checks.
- Keep README.md and README.de.md in sync. Record user-facing changes under Unreleased in CHANGELOG.md and agreed plans in ROADMAP.md.

## Releases

- Use vYYYYMMDD-N with the release date and next sequential revision. Update $scriptversion for a release, not each commit. Change the minimum compatible AIRAC only when technically necessary.
- Prepare the version and changelog through a PR. After release approval, tag the tested main commit with the exact script version. The tag starts publication automatically.
- Use Build-Release.ps1 and .github/workflows/release.yml. Keep run.bat, update.ps1 and custom-sample.ps1 at the root of euroscope-airac-updater.zip. Verify the public asset, digest and self-update path after publication.
