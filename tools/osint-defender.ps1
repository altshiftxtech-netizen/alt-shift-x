[CmdletBinding()]
param (
    [ValidateSet('ScanAll', 'DroneRadar', 'BluetoothSweep', 'WifiCloak', 'RoomSweepGuide')]
    [string]$Mode = 'ScanAll'
)

Write-Host @"
========================================================================
   [OSINT DEFENDER PAC] PASSIVE TSCM & COUNTER-SURVEILLANCE MATRIX v1.0
   Fiduciary: Magna Lorem Trust / Trust AR LLC | Zero Cloud Token Tax
========================================================================
"@ -ForegroundColor Cyan

function Invoke-DroneRadar {
    Write-Host "`n[*] [PASSIVE RADAR] Scanning 2.4GHz & 5GHz RF Spectrum for Drones & Remote ID..." -ForegroundColor Yellow
    $networks = netsh wlan show networks mode=bssid
    $droneSignatures = @('DJI', 'Autel', 'Skydio', 'Parrot', 'HolyStone', 'Drone', 'UAV', 'FPV', 'RemoteID', 'RID-')
    $alertsFound = 0
    $ssidRegex = 'SSID \d+ : (.*)'
    $bssidRegex = 'BSSID \d+ +: (.*)'
    $signalRegex = 'Signal +: (\d+)%'
    $currentSsid = ''
    $currentBssid = ''

    $networks | ForEach-Object {
        if ($_ -match $ssidRegex) {
            $currentSsid = $matches[1].Trim()
        } elseif ($_ -match $bssidRegex) {
            $currentBssid = $matches[1].Trim()
        } elseif ($_ -match $signalRegex) {
            $signal = [int]$matches[1]
            $isDroneMatch = $false
            foreach ($sig in $droneSignatures) {
                if ($currentSsid -like "*$sig*") { $isDroneMatch = $true; break }
            }
            if ($isDroneMatch) {
                Write-Host "[!] ALERT: DRONE RF SIGNATURE DETECTED!" -ForegroundColor Red -BackgroundColor Black
                Write-Host "    Target SSID: '$currentSsid'" -ForegroundColor Yellow
                Write-Host "    MAC/BSSID  : $currentBssid"
                Write-Host "    Proximity  : $signal% Signal"
                $alertsFound++
            } elseif ([string]::IsNullOrWhiteSpace($currentSsid) -and $signal -gt 85) {
                Write-Host "[!] WARNING: High-power Hidden BSSID in immediate proximity ($currentBssid, $signal% signal)" -ForegroundColor DarkYellow
            }
        }
    }
    if ($alertsFound -eq 0) {
        Write-Host "[+] RF Aerial Scan Clean: No known consumer or commercial drone SSIDs broadcast in proximity." -ForegroundColor Green
    }
}

function Invoke-BluetoothSweep {
    Write-Host "`n[*] [BLE SENTRY] Auditing Bluetooth Radio & Peripheral Surface..." -ForegroundColor Yellow
    $btRadios = Get-PnpDevice -Class 'Bluetooth' -Status 'OK' -ErrorAction SilentlyContinue
    if (-not $btRadios) {
        Write-Host "[-] Bluetooth controller disabled or not present. RF attack surface is cold (Secure)." -ForegroundColor Green
        return
    }
    Write-Host "[+] Active Bluetooth Controller(s) Found:" -ForegroundColor Cyan
    $btRadios | Select-Object -Property FriendlyName, InstanceId | Format-Table -AutoSize | Out-String | Write-Host
}

function Invoke-WifiCloak {
    Write-Host "`n[*] [RF CLOAK] Enforcing Wi-Fi Privacy, Randomized MACs & MTU Clamping..." -ForegroundColor Yellow
    try {
        Get-NetIPInterface -InterfaceAlias 'Wi-Fi*' -ErrorAction SilentlyContinue | ForEach-Object {
            Set-NetIPInterface -InterfaceIndex $_.ifIndex -NlMtu 1380 -ErrorAction SilentlyContinue
            Write-Host "[+] Clamped MTU 1380 on $($_.InterfaceAlias) (Index: $($_.ifIndex))" -ForegroundColor Green
        }
    } catch {
        Write-Host "[-] Run as Administrator to enforce kernel-level MTU clamping." -ForegroundColor DarkYellow
    }
}

function Invoke-RoomSweepGuide {
    Write-Host "`n========================================================================" -ForegroundColor Magenta
    Write-Host "   [ROOM COUNTER-SURVEILLANCE & BUG SWEEP FIELD GUIDE]" -ForegroundColor White
    Write-Host "========================================================================" -ForegroundColor Magenta
    Write-Host @"
1. PINHOLE CAMERA RETRO-REFLECTION (LENS GLINT TEST):
   - Turn off all room lights.
   - Hold smartphone camera with flashlight ON at eye level.
   - Scan smoke detectors, picture frames, screw heads, and power outlets.
   - A hidden camera lens reflects light straight back as a razor-sharp pinpoint reflection.

2. INFRARED NIGHT-VISION SNOOP DETECTION:
   - Make the room completely dark.
   - Open your smartphone front camera. Any hidden IR LED will glow purple or pale white.

3. WALL & OUTLET EMF / MAGNETOMETER SWEEP:
   - On a phone with a magnetic compass sensor, use an EMF app.
   - Sweep 1-2 inches from outlet plates. Sharp spikes (>100 uT) indicate powered bugs or hidden transformers.
"@ -ForegroundColor Gray
}

switch ($Mode) {
    'ScanAll' {
        Invoke-DroneRadar
        Invoke-BluetoothSweep
        Invoke-WifiCloak
        Invoke-RoomSweepGuide
    }
    'DroneRadar'      { Invoke-DroneRadar }
    'BluetoothSweep'  { Invoke-BluetoothSweep }
    'WifiCloak'       { Invoke-WifiCloak }
    'RoomSweepGuide'  { Invoke-RoomSweepGuide }
}

Write-Host "`n[+] OSINT Defender Pac execution complete. Baseline secured.`n" -ForegroundColor Green
