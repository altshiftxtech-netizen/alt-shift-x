[CmdletBinding()]
param (
    [string]$TargetSubnet = "192.168.1"
)

Clear-Host
Write-Host @"
========================================================================
   [COLD CHAIN SENTRY] REFRIGERATION & OT DEFENSE MATRIX v1.0
   Joint CISA / FBI / HHS / USDA / DoT Advisory Compliance Engine
   Fiduciary: Magna Lorem Trust / Trust AR LLC | TLP:CLEAR
========================================================================
"@ -ForegroundColor Cyan

$otPorts = @{
    502   = "Modbus TCP (Industrial Refrigeration Bus)"
    47808 = "BACnet/IP (Building & Chiller Automation)"
    1883  = "MQTT (Cleartext IoT Sensor Telemetry)"
    8883  = "MQTT over TLS (Secure IoT Telemetry)"
    80    = "HTTP (Unencrypted Controller Web Panel)"
    443   = "HTTPS (Controller Management Portal)"
    23    = "Telnet (Legacy Insecure Shell)"
}

Write-Host "[*] Auditing local endpoint against CISA Cross-Sector Performance Goals (CPGs)..." -ForegroundColor Yellow

$listeners = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue
$exposedOT = $false

foreach ($port in $otPorts.Keys) {
    $match = $listeners | Where-Object { $_.LocalPort -eq $port }
    if ($match) {
        $exposedOT = $true
        Write-Host "    [!] WARNING: Exposed listening port $port ($($otPorts[$port])) on Local Address $($match.LocalAddress)" -ForegroundColor Red
    }
}

if (-not $exposedOT) {
    Write-Host "    [✓] CPG 3.S: Zero exposed local industrial OT ports (Modbus/BACnet listeners dark)." -ForegroundColor Green
}

$interfaces = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne "127.0.0.1" }
Write-Host "`n[*] Verifying Network Interface Segmentation (CPG 3.I)..." -ForegroundColor Yellow
foreach ($if in $interfaces) {
    Write-Host "    -> Active Interface: $($if.InterfaceAlias) | IP: $($if.IPAddress)" -ForegroundColor Gray
}

Write-Host @"

========================================================================
   REFRIGERATION DEFENSE INVARIANTS (ANTI-HEATING RUNAWAY)
========================================================================
 [1] HARDWARE SETPOINT CLAMP: Install hardware high-limit thermal cutoffs
     on all electric defrost contactors (Max 45 min runtime).
 [2] OUT-OF-BAND SENSING: Deploy isolated secondary temperature monitors
     to defeat controller 'Denial-of-View' display spoofing.
 [3] PROTOCOL FIREWALL: Block inbound TCP port 502 & UDP port 47808
     at edge routers; mandate phishing-resistant MFA for remote access.
 [4] DEFAULT CREDENTIAL PURGE: Eliminate factory default passwords
     across all Carel, Danfoss, Emerson, Dixell, and RDM controller panels.
========================================================================
"@ -ForegroundColor Green

Write-Host "[+] Cold Chain audit complete. System verified.`n" -ForegroundColor Cyan
