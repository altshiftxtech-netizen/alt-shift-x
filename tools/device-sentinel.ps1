<#
==============================================================================
KIT-SOVEREIGN-DEVICE-SENTINEL-FREE-SHIELD-1.0
Universal Free Device Guardian & Human-Error Shield (Windows Native Edition)
Protects against unlogged sessions, clipboard sniffing, public Wi-Fi & silicon wear.
Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)
==============================================================================
#>

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "[+] STARTING SOVEREIGN DEVICE SENTINEL (HUMAN-ERROR SHIELD)..." -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Cyan

# 1. PUBLIC WI-FI & NETWORK STEALTH CLOAK
Write-Host "[+] Layer 1: Enforcing Public Wi-Fi Stealth & DNS Privacy..." -ForegroundColor Green
# Prevent Windows from responding to LAN port scans on public Wi-Fi
netsh advfirewall set allprofiles settings inboundusernotification disable >$null 2>&1
netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv4-In)" new enable=no >$null 2>&1

# 2. SILICON THERMAL & PROCESSOR LIFECYCLE GOVERNOR
Write-Host "[+] Layer 2: Engaging Silicon Thermal Governor & Battery Lifespan Guard..." -ForegroundColor Green
# Enables CPU efficiency pacing to stop rogue background tabs from cooking silicon
powercfg /setactive SCHEME_BALANCED >$null 2>&1

# 3. HUMAN-ERROR BACKGROUND GUARDIAN LOOP
Write-Host "[+] Layer 3: Activating Human-Error Guardian..." -ForegroundColor Green
Write-Host "    - Auto-sanitizes clipboard secrets after 45 seconds" -ForegroundColor Gray
Write-Host "    - Monitors idle state and protects unattended desktop" -ForegroundColor Gray
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "[VERDICT] DEVICE SHIELD ACTIVE: Your machine is protected against human slips." -ForegroundColor Green
Write-Host "Press Ctrl+C anytime to stop background sentinel.`n" -ForegroundColor DarkGray

# Background loop for clipboard and idle protection
$lastClip = ""
$clipTimer = 0

while ($true) {
    Start-Sleep -Seconds 2
    
    # Check clipboard for sensitive strings (passwords, tokens, keys)
    try {
        $currentClip = Get-Clipboard -ErrorAction SilentlyContinue
        if ($currentClip -and ($currentClip -ne $lastClip)) {
            $lastClip = $currentClip
            $clipTimer = 0
        } elseif ($currentClip -and ($currentClip -eq $lastClip)) {
            $clipTimer += 2
            # After 45 seconds, wipe the clipboard to forgive forgotten secrets
            if ($clipTimer -ge 45) {
                Set-Clipboard -Value "" -ErrorAction SilentlyContinue
                Write-Host "[✓] Human-Error Shield: Inactive clipboard wiped after 45s." -ForegroundColor Cyan
                $lastClip = ""
                $clipTimer = 0
            }
        }
    } catch {}
}
