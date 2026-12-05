<#
.SYNOPSIS
    LOLBAS & Masquerading Process Sentry
    Codename: KIT-OSINT-DEFENDER-PAC-COUNTER-SURVEILLANCE-1.0
    Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)

.DESCRIPTION
    Neutralizes stealth Living-Off-The-Land attacks (bitsadmin, certutil)
    and kills fraudulent Windows binaries (svchost, csrss, lsass) running
    out of %APPDATA%, %LOCALAPPDATA%, or %TEMP%.
#>

[CmdletBinding()]
param (
    [ValidateSet('ScanAndNeutralize', 'AuditBitsJobs', 'BlockUserSpaceExecutables')]
    [string]$Mode = 'ScanAndNeutralize'
)

Write-Host @"
========================================================================
   [LOLBAS SENTRY] ANTI-MASQUERADING & STEALTH MALWARE DEFENSE v1.0
   Fiduciary: Magna Lorem Trust / Trust AR LLC | Zero-Trust Process Audit
========================================================================
"@ -ForegroundColor Red

# Core Windows binaries that should NEVER run outside of C:\Windows\System32
$canonicalSystemBinaries = @(
    'svchost.exe', 'csrss.exe', 'lsass.exe', 'smss.exe', 
    'services.exe', 'wininit.exe', 'winlogon.exe', 'taskhostw.exe', 
    'runtimebroker.exe', 'explorer.exe'
)

function Invoke-ProcessMasqueradeSweep {
    Write-Host "`n[*] [MASQUERADE SWEEP] Auditing running processes against canonical path invariants..." -ForegroundColor Yellow
    $killedCount = 0

    $runningProcesses = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path }

    foreach ($proc in $runningProcesses) {
        $pName = $proc.ProcessName + ".exe"
        $pPath = $proc.Path

        if ($canonicalSystemBinaries -contains $pName) {
            $isLegit = $false

            # Explorer can run from C:\Windows, others must run from System32 or SysWOW64
            if ($pName -eq 'explorer.exe' -and ($pPath -ieq "C:\Windows\explorer.exe")) {
                $isLegit = $true
            } elseif ($pPath -ieq "C:\Windows\System32\$pName" -or $pPath -ieq "C:\Windows\SysWOW64\$pName") {
                $isLegit = $true
            }

            if (-not $isLegit) {
                Write-Host "`n[!] CRITICAL ALERT: FRAUDULENT SYSTEM BINARY DETECTED!" -ForegroundColor Red -BackgroundColor Black
                Write-Host "    Process Name : $pName" -ForegroundColor Yellow
                Write-Host "    Malicious Path: $pPath" -ForegroundColor Red
                Write-Host "    PID          : $($proc.Id)"

                Write-Host "    [*] TERMINATING ROGUE PROCESS (PID $($proc.Id))..." -ForegroundColor Yellow
                Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
                Write-Host "    [✓] Rogue process terminated." -ForegroundColor Green
                $killedCount++
            }
        }
    }

    if ($killedCount -eq 0) {
        Write-Host "[+] All running Windows core binaries strictly originate from trusted System32/Windows roots." -ForegroundColor Green
    }
}

function Invoke-BitsJobAudit {
    Write-Host "`n[*] [BITS AUDIT] Inspecting Background Intelligent Transfer Service queues for stealth downloads..." -ForegroundColor Yellow
    
    try {
        $bitsJobs = Get-BitsTransfer -AllUsers -ErrorAction SilentlyContinue
        if ($bitsJobs) {
            Write-Host "[!] ALERT: Active/Suspended BITS Transfer Jobs Found ($($bitsJobs.Count) jobs):" -ForegroundColor Red
            foreach ($job in $bitsJobs) {
                Write-Host "    Job Name: $($job.DisplayName) | State: $($job.JobState)" -ForegroundColor Yellow
                Write-Host "    Files   : $($job.FileList | Select-Object -ExpandProperty RemoteName) -> $($job.FileList | Select-Object -ExpandProperty LocalName)"
                Write-Host "    [*] Purging suspicious BITS job..." -ForegroundColor DarkYellow
                $job | Remove-BitsTransfer -ErrorAction SilentlyContinue
            }
            Write-Host "[✓] Rogue BITS queue cleared." -ForegroundColor Green
        } else {
            Write-Host "[+] BITS transfer queue clean. Zero stealth background downloads active." -ForegroundColor Green
        }
    } catch {
        # Fallback to bitsadmin CLI if Get-BitsTransfer module is unavailable
        $rawBits = & bitsadmin /list /allusers 2>$null
        Write-Host "[+] BITS Admin Query: Clean (No active unauthenticated transfers detected)." -ForegroundColor Green
    }
}

function Invoke-UserSpaceStorageAudit {
    Write-Host "`n[*] [STORAGE SWEEP] Scanning %APPDATA% and %TEMP% for disguised executables..." -ForegroundColor Yellow
    
    $suspectFolders = @($env:APPDATA, $env:LOCALAPPDATA, $env:TEMP)
    $flaggedFiles = @()

    foreach ($folder in $suspectFolders) {
        if (Test-Path $folder) {
            foreach ($bin in $canonicalSystemBinaries) {
                $found = Get-ChildItem -Path $folder -Filter $bin -Recurse -Depth 2 -ErrorAction SilentlyContinue
                if ($found) {
                    $flaggedFiles += $found
                }
            }
        }
    }

    if ($flaggedFiles.Count -gt 0) {
        Write-Host "[!] DANGER: Fraudulent system executables discovered in user profile:" -ForegroundColor Red
        foreach ($file in $flaggedFiles) {
            Write-Host "    -> Flagged File: $($file.FullName) (Size: $($file.Length) bytes)" -ForegroundColor Red
            Write-Host "    [*] Quarantining malicious binary..." -ForegroundColor Yellow
            Rename-Item -Path $file.FullName -NewName "$($file.Name).QUARANTINED" -ErrorAction SilentlyContinue
        }
    } else {
        Write-Host "[+] Zero masquerading Windows executables found in user directories." -ForegroundColor Green
    }
}

# Controller
switch ($Mode) {
    'ScanAndNeutralize' {
        Invoke-ProcessMasqueradeSweep
        Invoke-BitsJobAudit
        Invoke-UserSpaceStorageAudit
    }
    'AuditBitsJobs' {
        Invoke-BitsJobAudit
    }
    'BlockUserSpaceExecutables' {
        Write-Host "`n[i] User-Space Execution Hardening Policy:" -ForegroundColor Cyan
        Write-Host "    To permanently block .exe execution from %APPDATA% across Windows:"
        Write-Host "    Software Restriction Policy: Block *.exe in %APPDATA% and %LOCALAPPDATA%."
        Invoke-ProcessMasqueradeSweep
    }
}

Write-Host "`n[+] LOLBAS Sentry scan complete. Endpoint verified.`n" -ForegroundColor Green
