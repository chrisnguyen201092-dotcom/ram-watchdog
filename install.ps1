# RAM Watchdog Installer
# Run: powershell -ExecutionPolicy Bypass -File install.ps1

$toolsDir = "$env:USERPROFILE\tools"
$scriptUrl = "https://raw.githubusercontent.com/chrisnguyen201092-dotcom/ram-watchdog/main/ram-watchdog.ps1"
$vbsUrl = "https://raw.githubusercontent.com/chrisnguyen201092-dotcom/ram-watchdog/main/ram-watchdog.vbs"

# Create tools directory
if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir | Out-Null }

# Download files
Write-Host "[install] Downloading ram-watchdog..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $scriptUrl -OutFile "$toolsDir\ram-watchdog.ps1" -UseBasicParsing
Invoke-WebRequest -Uri $vbsUrl -OutFile "$toolsDir\ram-watchdog.vbs" -UseBasicParsing

# Create startup shortcut
$startupDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut("$startupDir\RAM-Watchdog.lnk")
$shortcut.TargetPath = "$toolsDir\ram-watchdog.vbs"
$shortcut.WindowStyle = 7
$shortcut.Save()

# Start now
Start-Process wscript -ArgumentList "`"$toolsDir\ram-watchdog.vbs`"" -WindowStyle Hidden

Write-Host ""
Write-Host "[install] Done! RAM Watchdog is running." -ForegroundColor Green
Write-Host "  Script:  $toolsDir\ram-watchdog.ps1" -ForegroundColor Gray
Write-Host "  Log:     $toolsDir\ram-watchdog.log" -ForegroundColor Gray
Write-Host "  Startup: auto (runs at login)" -ForegroundColor Gray
Write-Host ""
Write-Host "  Rules:" -ForegroundColor Cyan
Write-Host "    python.exe  > 8 GB  -> KILL" -ForegroundColor Gray
Write-Host "    node.exe    > 4 GB  -> KILL" -ForegroundColor Gray
Write-Host "    System RAM  > 90%   -> KILL heaviest" -ForegroundColor Gray
