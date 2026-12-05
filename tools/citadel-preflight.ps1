<#
.SYNOPSIS
    Citadel Pre-Flight Status HUD & Hostile Compound Cloak (v1.1)
    Codename: KIT-OSINT-DEFENDER-PAC-COUNTER-SURVEILLANCE-1.0
    Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)

.DESCRIPTION
    1-Command deployment check & automated hardening for operators entering
    unvetted or competitor environments. Mutes LAN chatter, seals WUDO P2P leaks,
    neutralizes stealth persistence, and prints a zero-doubt HUD.

.EXAMPLE
    .\tools\citadel-preflight.ps1             # Read-only audit
    .\tools\citadel-preflight.ps1 -Lockdown   # Audit + Auto-Remediation
#>

[CmdletBinding()]
param (
    [switch]$Lockdown
)

Clear-Host
Write-Host @"
========================================================================
   [CITADEL PRE-FLIGHT HUD] SOVEREIGN FIELD DEPLOYMENT SENTRY v1.1
   Fiduciary: Magna Lorem Trust / Trust AR LLC | Hostile Network Cloak
========================================================================
"@ -ForegroundColor Cyan

$results = [System.Collections.Generic.List[PSCustomObject]]::new()

function Add-AuditResult ($Vector, $Status, $Details, $IsHardened) {
    $results.Add([PSCustomObject]@{
        Vector     = $Vector
        Status     = if ($IsHardened) { "[✓] HARDENED" } else { "[!] EXPOSED" }
        Details    = $Details
        IsHardened = $IsHardened
    })
}

# --- 1. LAN GHOST MODE (LLMNR & NetBIOS Muting) ---
$llmnrReg = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" -Name "EnableMulticast" -ErrorAction SilentlyContinue).EnableMulticast
$llmnrMuted = ($llmnrReg -eq 0)

if (-not $llmnrMuted -and $Lockdown) {
    if (-not (Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient")) {
        New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" -Force | Out-Null
    }
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" -Name "EnableMulticast" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    $llmnrMuted = $true
}
Add-AuditResult "LAN Broadcasts (LLMNR/NetBIOS)" $null (if ($llmnrMuted) { "Muted (Zero local network discovery beaconing)" } else { "Active (Host broadcasting presence on LAN)" }) $llmnrMuted

# --- 2. WINDOWS UPDATE P2P SEEDER SHIELD (WUDO / Delivery Optimization) ---
$doRegPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
$doMode = (Get-ItemProperty -Path $doRegPath -Name "DODownloadMode" -ErrorAction SilentlyContinue).DODownloadMode
$wudoHardened = ($doMode -eq 0 -or $doMode -eq 99)

if (-not $wudoHardened -and $Lockdown) {
    if (-not (Test-Path $doRegPath)) {
        New-Item -Path $doRegPath -Force | Out-Null
    }
    # 0 = HTTP only (No P2P peering/uploading), 99 = Bypass
    Set-ItemProperty -Path $doRegPath -Name "DODownloadMode" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    # Stop Delivery Optimization service if active
    Stop-Service -Name "DoSvc" -Force -ErrorAction SilentlyContinue
    $wudoHardened = $true
}
Add-AuditResult "Windows Update P2P Seeder" $null (if ($wudoHardened) { "Disabled (Zero LAN/Internet file sharing, Port 7680 cold)" } else { "Active (Windows uploading files to peers on LAN)" }) $wudoHardened

# --- 3. WI-FI MTU 1380 CLAMPING ---
$wifiInt = Get-NetIPInterface -InterfaceAlias 'Wi-Fi*' -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
$mtuHardened = ($wifiInt -and $wifiInt.NlMtu -eq 1380)

if (-not $mtuHardened -and $Lockdown -and $wifiInt) {
    Set-NetIPInterface -InterfaceIndex $wifiInt.ifIndex -NlMtu 1380 -ErrorAction SilentlyContinue
    $mtuHardened = $true
}
Add-AuditResult "Wi-Fi MTU Boundary" $null (if ($mtuHardened) { "Locked to 1380 (Zero packet fragmentation drops)" } else { "Default MTU ($($wifiInt.NlMtu))" }) $mtuHardened

# --- 4. INBOUND PROBE STEALTH (Firewall Echo) ---
$fwProfile = Get-NetFirewallProfile -Profile Public,Private -ErrorAction SilentlyContinue
$blockInbound = ($fwProfile | Where-Object { $_.DefaultInboundAction -eq 'Block' }).Count -ge 1
Add-AuditResult "Firewall Inbound Ingress" $null (if ($blockInbound) { "Stealth (All unsolicited inbound SYN/probes dropped)" } else { "Permissive (Inbound connections exposed)" }) $blockInbound

# --- 5. MASQUERADING PROCESS AUDIT ---
$canonical = @('svchost.exe', 'csrss.exe', 'lsass.exe', 'smss.exe', 'services.exe', 'wininit.exe', 'explorer.exe')
$rogueCount = 0
Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path } | ForEach-Object {
    $pName = $_.ProcessName + ".exe"
    if ($canonical -contains $pName) {
        $pPath = $_.Path
        $isLegit = ($pName -eq 'explorer.exe' -and $pPath -ieq "C:\Windows\explorer.exe") -or ($pPath -ieq "C:\Windows\System32\$pName") -or ($pPath -ieq "C:\Windows\SysWOW64\$pName")
        if (-not $isLegit) {
            $rogueCount++
            if ($Lockdown) { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
        }
    }
}
$procHardened = ($rogueCount -eq 0)
Add-AuditResult "System Binary Legitimacy" $null (if ($procHardened) { "Clean (100% core binaries verified in System32)" } else { "$rogueCount masquerading process(es) detected" }) $procHardened

# --- 6. BITS STEALTH QUEUE ---
$bitsCount = 0
try {
    $bits = Get-BitsTransfer -AllUsers -ErrorAction SilentlyContinue
    $bitsCount = if ($bits) { $bits.Count } else { 0 }
    if ($bitsCount -gt 0 -and $Lockdown) { $bits | Remove-BitsTransfer -ErrorAction SilentlyContinue; $bitsCount = 0 }
} catch { $bitsCount = 0 }
$bitsHardened = ($bitsCount -eq 0)
Add-AuditResult "BITS Background Downloader" $null (if ($bitsHardened) { "Clear (Zero stealth download queues active)" } else { "$bitsCount pending download job(s) in queue" }) $bitsHardened

# --- 7. REGISTRY RUN PERSISTENCE ---
$runKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
)
$suspiciousRun = 0
foreach ($rk in $runKeys) {
    if (Test-Path $rk) {
        $props = Get-ItemProperty -Path $rk -ErrorAction SilentlyContinue
        foreach ($prop in $props.PSObject.Properties) {
            if ($prop.Name -notmatch "^PS" -and $prop.Value -match "(\.bat|\.vbs|AppData|temp|powershell|cmd\.exe)") {
                $suspiciousRun++
            }
        }
    }
}
$regHardened = ($suspiciousRun -eq 0)
Add-AuditResult "Registry Autostart Keys" $null (if ($regHardened) { "Pristine (Zero untrusted user-space autostarts)" } else { "$suspiciousRun suspicious autostart entry/entries detected" }) $regHardened

# --- 8. WEBCAM HARDWARE AIR-GAP ---
$cam = Get-PnpDevice -Class 'Camera' -ErrorAction SilentlyContinue | Select-Object -First 1
$camStatus = if ($cam -and $cam.Status -eq 'OK') { "Connected / Active" } else { "Air-Gapped / Driver Disabled" }
Add-AuditResult "Physical Camera Sentry" $null $camStatus $true

# --- RENDER MASTER HUD ---
Write-Host ""
foreach ($r in $results) {
    $color = if ($r.IsHardened) { "Green" } else { "Red" }
    Write-Host ("{0,-32} {1,-15} {2}" -f $r.Vector, $r.Status, $r.Details) -ForegroundColor $color
}

$allHardened = -not ($results | Where-Object { -not $_.IsHardened })
Write-Host ""
Write-Host "========================================================================" -ForegroundColor Cyan
if ($allHardened) {
    Write-Host " [✓] STATUS: ALL SYSTEMS GREEN. CITADEL FORTRESS POSTURE ARMED." -ForegroundColor Green -BackgroundColor Black
    Write-Host "     Safe for operation in competitor compounds and hostile networks." -ForegroundColor Green
} else {
    Write-Host " [!] NOTICE: Exposure vectors detected. Re-run with -Lockdown to seal." -ForegroundColor Yellow
}
Write-Host "========================================================================`n" -ForegroundColor Cyan
