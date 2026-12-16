# WinGet publication

WinGet packages live in [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs).
Automation can only **update** a package that already exists there. The first
version must be submitted manually (or with `wingetcreate new`).

Suggested package identifier: **`Staalmannen.SwineWM`**
(Publisher.Package — matches GitHub owner + product name.)

## One-time: first package

On a Windows machine with [wingetcreate](https://github.com/microsoft/winget-create):

```powershell
# Download the tool
Invoke-WebRequest https://aka.ms/wingetcreate/latest -OutFile wingetcreate.exe

# Point at the latest MSI from GitHub Releases
.\wingetcreate.exe new https://github.com/staalmannen/SwineWM/releases/download/0.5.1/SwineWM-0.5.1-win64.msi
```

Fill in:

- **Package identifier:** `Staalmannen.SwineWM`
- **Publisher:** Jens Staal (or the name you prefer on the account)
- **Package name:** SwineWM
- **License:** MIT
- **Short description:** Sway-compatible tiling window manager and shell for Windows
- **Package URL:** https://github.com/staalmannen/SwineWM
- **Installer type:** msi (detected)

Submit the PR to `microsoft/winget-pkgs`. After it merges, set:

| Variable / secret | Value |
| --- | --- |
| Variable `WINGET_PACKAGE_ID` | `Staalmannen.SwineWM` |
| Secret `WINGET_TOKEN` | Classic PAT with `public_repo` (and `workflow` if the action syncs workflows). Prefer a bot account that forks `winget-pkgs`. |

Subsequent tag releases run the `winget` job and open update PRs via
[vedantmgoyal9/winget-releaser](https://github.com/vedantmgoyal9/winget-releaser).

## Manual update (without CI)

```powershell
.\wingetcreate.exe update Staalmannen.SwineWM `
  --version 0.6.0 `
  --urls https://github.com/staalmannen/SwineWM/releases/download/0.6.0/SwineWM-0.6.0-win64.msi `
  --submit --token $env:WINGET_TOKEN
```
