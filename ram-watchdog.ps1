# RAM Watchdog — Auto-kill processes exceeding memory limits
# Usage: wscript ram-watchdog.vbs (hidden, no popup)
# Runs every 10 seconds, lightweight (~1MB RAM)

# ---- CONFIG ----

# Per-process RAM limits (MB)
$rules = @{
    "python"             = 8192   # 8 GB
    "node"               = 4096   # 4 GB
    "bun"                = 4096   # 4 GB
    "com.docker.backend" = 16384  # 16 GB (warn only)
}

$warnOnly = @("com.docker.backend")

# System-wide RAM threshold (percentage)
$systemRamThresholdPercent = 90

# Processes safe from system-wide kill (never touch these)
$protected = @(
    "System", "svchost", "csrss", "wininit", "winlogon", "smss",
    "lsass", "services", "dwm", "explorer", "SearchHost",
    "claude", "cursor", "code", "WindowsTerminal", "powershell"
)

# Log file (silent operation, check logs if needed)
$logFile = "$env:USERPROFILE\tools\ram-watchdog.log"

$intervalSeconds = 10

# ---- HELPERS ----

function Write-Log($msg) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $msg"
    Add-Content -Path $logFile -Value $line -ErrorAction SilentlyContinue
}

function Get-SystemRamPercent {
    $os = Get-CimInstance Win32_OperatingSystem
    $used = $os.TotalVisibleMemorySize - $os.FreePhysicalMemory
    return [math]::Round(($used / $os.TotalVisibleMemorySize) * 100, 1)
}

# ---- MAIN LOOP ----

Write-Log "Watchdog started. Interval: ${intervalSeconds}s"

while ($true) {
    # --- Rule 1: Per-process limits ---
    foreach ($rule in $rules.GetEnumerator()) {
        $procName = $rule.Key
        $limitMB = $rule.Value

        Get-Process -Name $procName -ErrorAction SilentlyContinue | ForEach-Object {
            $rssMB = [math]::Round($_.WorkingSet64 / 1MB, 0)
            if ($rssMB -gt $limitMB) {
                if ($warnOnly -contains $procName) {
                    Write-Log "WARN: $($_.ProcessName) PID=$($_.Id) RSS=${rssMB}MB > ${limitMB}MB"
                } else {
                    Write-Log "KILL: $($_.ProcessName) PID=$($_.Id) RSS=${rssMB}MB > ${limitMB}MB"
                    try { $_.Kill() } catch { Write-Log "FAIL: Could not kill PID $($_.Id)" }
                }
            }
        }
    }

    # --- Rule 2: System-wide RAM pressure ---
    $ramPercent = Get-SystemRamPercent
    if ($ramPercent -gt $systemRamThresholdPercent) {
        Write-Log "SYSTEM RAM HIGH: ${ramPercent}% used (threshold: ${systemRamThresholdPercent}%)"

        # Find heaviest non-protected process
        $target = Get-Process -ErrorAction SilentlyContinue |
            Where-Object { $protected -notcontains $_.ProcessName } |
            Sort-Object WorkingSet64 -Descending |
            Select-Object -First 1

        if ($target) {
            $targetMB = [math]::Round($target.WorkingSet64 / 1MB, 0)
            Write-Log "EMERGENCY KILL: $($target.ProcessName) PID=$($target.Id) RSS=${targetMB}MB (heaviest non-protected)"
            try { $target.Kill() } catch { Write-Log "FAIL: Could not kill PID $($target.Id)" }
        }
    }

    Start-Sleep -Seconds $intervalSeconds
}
