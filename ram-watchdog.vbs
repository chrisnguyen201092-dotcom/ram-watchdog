' RAM Watchdog launcher — runs PowerShell completely hidden (no popup)
Set objShell = CreateObject("WScript.Shell")
userProfile = objShell.ExpandEnvironmentStrings("%USERPROFILE%")
objShell.Run "powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & userProfile & "\tools\ram-watchdog.ps1""", 0, False
