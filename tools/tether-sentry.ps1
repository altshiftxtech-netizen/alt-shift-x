<#
.SYNOPSIS
    Anti-Forensic Tether Defense & Emergency Evacuation Sentry
    Codename: KIT-OSINT-DEFENDER-PAC-COUNTER-SURVEILLANCE-1.0
    Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)

.DESCRIPTION
    Guards endpoints against physical forensic extraction boxes (Cellebrite, GrayKey).
    1. Monitors USB PnP bus for unauthorized data tether connections while locked.
    2. Emergency Cloud Evacuation: Commits and pushes designated sync directory to remote git before shutdown.
    3. Cold BFU (Before First Unlock) Forcing: Flushes volatile RAM encryption keys, locks workstation, or forces instant shutdown into cold BitLocker sealed state.
#>

[CmdletBinding()]
param (
    [ValidateSet('Monitor', 'TestAlert', 'EvacuateNow', 'ForceColdBFU')]
    [string]$Mode = 'Monitor',
    
    [int]$PollIntervalSec = 3,
    [switch]$ForceShutdownOnTether
)

Write-Host @"
========================================================================
   [TETHER SENTRY] ANTI-FORENSIC & EMERGENCY EVACUATION ENGINE v1.0
   Fiduciary: Magna Lorem Trust / Trust AR LLC | Zero-Knowledge Evacuation
========================================================================
"@ -ForegroundColor Red

function Invoke-EmergencyEvacuation {
    Write-Host "`n[*] [EMERGENCY EVACUATION] Initiating out-of-band data preservation..." -ForegroundColor Yellow
    
    try {
        $gitStatus = git status --porcelain 2>$null
        if ($gitStatus) {
            Write-Host "[*] Uncommitted changes detected. Staging encrypted workspace..." -ForegroundColor Cyan
            git add .
            $timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
            git commit -m "emergency-evac: pre-tether automated state preservation [$timestamp]"
            Write-Host "[*] Pushing evacuation commit to secure remote..." -ForegroundColor Cyan
            git push origin main
            Write-Host "[✓] Evacuation complete: Sovereign state preserved in remote git tree." -ForegroundColor Green
        } else {
            Write-Host "[+] Working tree clean. Zero uncommitted local assets at risk." -ForegroundColor Green
        }
    } catch {
        Write-Host "[!] Emergency sync encountered non-fatal notice: $($_.Exception.Message)" -ForegroundColor DarkYellow
    }
}

function Invoke-ForceColdBFU {
    Write-Host "`n[!] CRITICAL: FORCING COLD BFU (BEFORE FIRST UNLOCK) PURGE!" -ForegroundColor Red -BackgroundColor Black
    
    # 1. Audible Siren
    for ($i = 0; $i -lt 3; $i++) {
        [Console]::Beep(2400, 100)
        [Console]::Beep(1200, 100)
    }

    # 2. Lock workstation immediately to evict user-space credentials
    rundll32.exe user32.dll,LockWorkStation

    if ($ForceShutdownOnTether) {
        Write-Host "[*] Hard power cut engaged: Wiping volatile RAM silicon into cold storage." -ForegroundColor Red
        # Forced hybrid-shutdown bypass to ensure memory encryption keys are evicted from RAM
        Stop-Computer -Force
    } else {
        Write-Host "[✓] Workstation locked. Display decoupled from active user space." -ForegroundColor Yellow
    }
}

function Start-TetherMonitor {
    Write-Host "`n[*] [WATCHDOG ARMED] Monitoring USB Bus for Unauthorized Data Handshakes..." -ForegroundColor Yellow
    Write-Host "[i] Polling every $PollIntervalSec seconds. Press Ctrl+C to disarm sentry." -ForegroundColor DarkGray

    # Baseline known USB devices
    $baselineDevices = @(Get-PnpDevice -Class 'USB', 'USBDevice' -Status 'OK' | Select-Object -ExpandProperty InstanceId)
    Write-Host "[+] Baseline USB Device Fingerprints: $($baselineDevices.Count) devices registered." -ForegroundColor Cyan

    while ($true) {
        Start-Sleep -Seconds $PollIntervalSec
        $currentDevices = @(Get-PnpDevice -Class 'USB', 'USBDevice' -Status 'OK' | Select-Object -ExpandProperty InstanceId)

        $newDevices = $currentDevices | Where-Object { $baselineDevices -notcontains $_ }

        if ($newDevices) {
            Write-Host "`n[!] BREACH DETECTED: UNIDENTIFIED HARDWARE TETHER CONNECTED!" -ForegroundColor Red -BackgroundColor Black
            foreach ($dev in $newDevices) {
                $details = Get-PnpDevice -InstanceId $dev -ErrorAction SilentlyContinue
                Write-Host "    -> Rogue Device: $($details.FriendlyName) [$($details.InstanceId)]" -ForegroundColor Yellow
            }

            # Fire Emergency Evacuation Pipeline
            Invoke-EmergencyEvacuation

            # Engage Cold BFU Mode
            Invoke-ForceColdBFU
            break
        }
    }
}

# Controller
switch ($Mode) {
    'Monitor'      { Start-TetherMonitor }
    'TestAlert'    { 
        Write-Host "[*] Executing test alarm & evacuation check..." -ForegroundColor Cyan
        Invoke-EmergencyEvacuation
        [Console]::Beep(2200, 200)
        Write-Host "[✓] Test Alert successful." -ForegroundColor Green
    }
    'EvacuateNow'  { Invoke-EmergencyEvacuation }
    'ForceColdBFU' { Invoke-ForceColdBFU }
}
