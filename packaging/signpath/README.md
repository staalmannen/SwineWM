# SignPath Foundation (free Authenticode for SwineWM)

SignPath Foundation provides free OV-level code signing for approved open-source
projects. The certificate is issued to **SignPath Foundation**; the private key
never leaves their HSM. Builds must come from a trusted GitHub Actions workflow
on GitHub-hosted runners.

Project docs already planned this for 1.0 (`doc/project_summary.md`,
`doc/packaging.md`). This directory and the `sign` job in
`.github/workflows/build.yml` implement the CI side; the Foundation application
and one-time SignPath project setup are manual.

## Eligibility (summary)

- OSI-approved license (SwineWM is MIT) covering all components
- Public repository, actively maintained, already released
- No malware / dual-licensing tricks
- Team uses MFA on GitHub and on SignPath
- Signing only of binaries built from this repository

Full terms: https://signpath.org/terms.html  
Apply: https://signpath.org/apply.html (or the current “Apply” link on signpath.org)

## Application checklist

1. Open https://signpath.org/apply.html and submit:
   - Repository: `https://github.com/staalmannen/SwineWM`
   - License: MIT
   - Short description (Sway-compatible tiling shell for Windows; native Win32)
   - Download / releases page URL
2. Wait for Foundation review. Small or very new projects are sometimes asked
   to reapply after more public traction; that is their discretion.
3. After acceptance:
   - Create / join the SignPath organization for the project
   - Create a **project** (slug e.g. `swinewm`)
   - Link the **GitHub.com** trusted build system and install the
     [SignPath GitHub App](https://github.com/apps/signpath) on the repo
   - Create a **signing policy** (e.g. `release-signing`) restricted to tag
     builds if you prefer
   - Create an **artifact configuration** that matches what CI uploads
     (see `artifact-configuration.xml` in this folder)
   - Create an API token for a user with **submitter** rights

## Repository configuration (after approval)

**Variables** (Settings → Secrets and variables → Actions → Variables):

| Name | Example |
| --- | --- |
| `SIGNPATH_ENABLED` | `true` |
| `SIGNPATH_ORGANIZATION_ID` | UUID from SignPath org URL |
| `SIGNPATH_PROJECT_SLUG` | `swinewm` |
| `SIGNPATH_SIGNING_POLICY_SLUG` | `release-signing` |
| `SIGNPATH_ARTIFACT_CONFIGURATION_SLUG` | `msi-and-zip` (or omit for default) |

**Secrets:**

| Name | Value |
| --- | --- |
| `SIGNPATH_API_TOKEN` | API token with submitter role |

Until `SIGNPATH_ENABLED=true` and the token are set, tag builds publish
**unsigned** MSI/zip exactly as before (pass-through job).

## What gets signed

The workflow uploads the MSI and the portable zip produced by CPack. The
artifact configuration should sign:

- The `.msi` (Windows Installer Authenticode)
- Nested PE files inside the `.zip` (`swinewm.exe`, `swinemenu.exe`,
  `swinemsg.exe`, `notify-send.exe`, `makoctl.exe`)

Adjust `artifact-configuration.xml` in the SignPath UI to match your exact
layout if CPack naming changes.

## Manual approval

SignPath Foundation policies often require a human **approver** for each
signing request. If requests stay pending, check the SignPath web UI and
approve (or tighten the policy to auto-approve tag builds from this repo only
if the Foundation allows it).

## Verification

After a signed release:

```powershell
Get-AuthenticodeSignature .\SwineWM-*-win64.msi
# Status should be Valid; SignerCertificate subject includes SignPath Foundation
```

SmartScreen reputation still builds over time with downloads; signing removes
the “Unknown publisher” barrier and reduces Defender heuristic friction.
