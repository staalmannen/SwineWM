# Chocolatey package

Community packages require a [Chocolatey account](https://community.chocolatey.org/account),
moderation of the **first** version, and an API key for later pushes.

Package id: **`swinewm`** (matches the folder under `packaging/chocolatey/`).

## One-time setup

1. Create an account at https://community.chocolatey.org and open
   https://community.chocolatey.org/account to copy your API key.
2. Locally test a package (optional but recommended before CI):

   ```powershell
   # After filling VERSION / URL / CHECKSUM in the files or using the CI script logic
   choco pack packaging/chocolatey/swinewm/swinewm.nuspec
   choco install swinewm -source . -y
   choco uninstall swinewm -y
   ```

3. Push the first version and wait for moderation:

   ```powershell
   choco push swinewm.<version>.nupkg --source https://push.chocolatey.org/ --api-key $env:CHOCOLATEY_API_KEY
   ```

4. Repository settings:

   | Variable / secret | Value |
   | --- | --- |
   | Variable `CHOCOLATEY_PACKAGE_ID` | `swinewm` |
   | Secret `CHOCOLATEY_API_KEY` | from the Chocolatey account page |

Tag releases then run the `chocolatey` job, which rewrites `{{VERSION}}`,
`{{URL}}`, and `{{CHECKSUM}}` from the GitHub Release assets and pushes the
nupkg.

## Notes

- The package installs the **MSI** (per-machine, admin). Portable zip users
  should download from GitHub Releases.
- Chocolatey moderation can take hours to days for new packages; subsequent
  versions from the same maintainer are usually faster.
- Do not commit API keys. CI uses the repository secret only.
