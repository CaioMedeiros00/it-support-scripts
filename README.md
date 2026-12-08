# IT Support Scripts

Small PowerShell scripts for everyday Windows support tasks.

| Script | What it does |
|---|---|
| `Get-SystemInfo.ps1` | Collects the PC's name, model, serial number, OS, CPU, RAM, disk space, IP addresses and uptime, ready to paste into a support ticket |
| `Install-StandardApps.ps1` | Installs a standard set of apps on a new PC with winget |
| `Clear-OldTempFiles.ps1` | Frees disk space by deleting old files from the user's temp folder |

## Run a script

Open PowerShell in this folder, then:

```powershell
# Allow local scripts for this session only
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\Get-SystemInfo.ps1
.\Install-StandardApps.ps1 -WhatIf
.\Clear-OldTempFiles.ps1 -WhatIf
```

The install and clean-up scripts support `-WhatIf`, so you can see what they would do before they change anything.
