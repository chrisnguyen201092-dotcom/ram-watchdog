# RAM Watchdog

Lightweight PowerShell watchdog that auto-kills processes exceeding RAM limits. Runs hidden, starts at login.

## Install (1 command)

```powershell
powershell -ExecutionPolicy Bypass -Command "iwr https://raw.githubusercontent.com/chrisnguyen201092-dotcom/ram-watchdog/main/install.ps1 -UseBasicParsing | iex"
```

## What it does

| Rule | Trigger | Action |
|------|---------|--------|
| `python.exe` | > 8 GB RAM | Kill |
| `node.exe` | > 4 GB RAM | Kill |
| `com.docker.backend` | > 16 GB RAM | Warn (log only) |
| System RAM | > 90% total | Kill heaviest non-protected process |

Protected processes (never killed): System, svchost, csrss, dwm, explorer, claude, cursor, code, powershell, WindowsTerminal.

## Files

| File | Location |
|------|----------|
| Script | `~/tools/ram-watchdog.ps1` |
| Launcher | `~/tools/ram-watchdog.vbs` |
| Log | `~/tools/ram-watchdog.log` |
| Startup | `%APPDATA%\...\Startup\RAM-Watchdog.lnk` |

## Control

```powershell
# Stop
Get-Process powershell | Where { $_.CommandLine -like '*ram-watchdog*' } | Stop-Process

# Disable auto-start
Remove-Item "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\RAM-Watchdog.lnk"

# Customize limits — edit ~/tools/ram-watchdog.ps1, change $rules hashtable
```
