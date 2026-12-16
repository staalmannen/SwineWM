# Packaging addendum: code signing, WinGet, Chocolatey

This addendum extends [packaging.md](packaging.md). Apply the workflow and
`packaging/` tree from the contribution, then follow the one-time setup below.

## Code signing (SignPath Foundation)

Unsigned MSI/exe files trigger SmartScreen (“Windows protected your PC”) and
are more often flagged by Defender heuristics (hooks, synthetic input, shell
replacement). A lasting fix is Authenticode signing.

**Free path for this project:** [SignPath Foundation](https://signpath.org/) —
OV-level certificate issued to *SignPath Foundation*, HSM-backed keys, GitHub
Actions integration. Azure Trusted Signing is an alternative (~USD 10/month)
and is **not** free; it also has regional eligibility limits.

### Status in CI

| Condition | Behaviour |
| --- | --- |
| Tag build, `SIGNPATH_ENABLED` ≠ `true` or no API token | Unsigned MSI + zip (same as today) |
| Tag build, signing enabled and configured | Sign job runs; release attaches signed artifacts |

Setup, artifact configuration, and verification steps:
[packaging/signpath/README.md](../packaging/signpath/README.md).

After signed releases ship, update the “Code signing” and “Antivirus warnings”
sections of `packaging.md` to say that Release assets are signed and that a
folder exclusion is less often needed (behaviour-based detections can still
occur).

## WinGet

Packages are PRs into [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs).
The first version must exist before automation can update it.

1. One-time: `wingetcreate new <msi-url>` → PR (see [packaging/winget/README.md](../packaging/winget/README.md)).
2. Set variable `WINGET_PACKAGE_ID` (e.g. `Staalmannen.SwineWM`) and secret
   `WINGET_TOKEN` (classic PAT, `public_repo`).
3. Later tag releases open update PRs via the `winget` job.

Install once published:

```text
winget install Staalmannen.SwineWM
```

## Chocolatey

1. Create a community account and API key.
2. Land the first `swinewm` nupkg (moderation required): templates under
   [packaging/chocolatey/swinewm/](../packaging/chocolatey/swinewm/).
3. Set variable `CHOCOLATEY_PACKAGE_ID=swinewm` and secret `CHOCOLATEY_API_KEY`.
4. Later tags push via the `chocolatey` job.

```text
choco install swinewm
```

## Repository variables and secrets (summary)

| Kind | Name | Purpose |
| --- | --- | --- |
| Variable | `SIGNPATH_ENABLED` | `true` to run the sign job on tags |
| Variable | `SIGNPATH_ORGANIZATION_ID` | SignPath org UUID |
| Variable | `SIGNPATH_PROJECT_SLUG` | e.g. `swinewm` |
| Variable | `SIGNPATH_SIGNING_POLICY_SLUG` | e.g. `release-signing` |
| Variable | `SIGNPATH_ARTIFACT_CONFIGURATION_SLUG` | optional |
| Variable | `WINGET_PACKAGE_ID` | e.g. `Staalmannen.SwineWM` |
| Variable | `CHOCOLATEY_PACKAGE_ID` | e.g. `swinewm` |
| Secret | `SIGNPATH_API_TOKEN` | SignPath submitter token |
| Secret | `WINGET_TOKEN` | GitHub classic PAT for winget-pkgs PRs |
| Secret | `CHOCOLATEY_API_KEY` | Chocolatey push API key |

Jobs that lack the required variable/secret are skipped; releases still publish
to GitHub.

## Making a release (unchanged flow)

1. Update `CHANGELOG.md`.
2. Merge to `main`, tag, push the tag.
3. CI: build → (optional sign) → GitHub Release → (optional winget PR) →
   (optional chocolatey push).

If SignPath requires manual approval of the signing request, approve it in the
SignPath UI so the release job is not delayed past the action timeout.
