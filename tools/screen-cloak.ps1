Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ([System.Management.Automation.PSTypeName]'WinFormsCloakUtil').Type) {
    Add-Type -TypeDefinition @"
    using System;
    using System.Runtime.InteropServices;
    public class WinFormsCloakUtil {
        [DllImport("user32.dll")]
        public static extern short GetAsyncKeyState(int vKey);
        [DllImport("user32.dll")]
        public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);
        [DllImport("user32.dll")]
        public static extern int GetWindowLong(IntPtr hWnd, int nIndex);
    }
"@
}

$cloakForm = New-Object System.Windows.Forms.Form
$cloakForm.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$cloakForm.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$cloakForm.Location = [System.Drawing.Point]::new(0, 0)
$cloakForm.Size = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Size
$cloakForm.TopMost = $true
$cloakForm.ShowInTaskbar = $false
$cloakForm.BackColor = [System.Drawing.Color]::FromArgb(10, 10, 12)
$cloakForm.Opacity = 0.0
$cloakForm.Show()

$WS_EX_TRANSPARENT = 0x00000020
$WS_EX_LAYERED = 0x00080000
$GWL_EXSTYLE = -20
$style = [WinFormsCloakUtil]::GetWindowLong($cloakForm.Handle, $GWL_EXSTYLE)
$null = [WinFormsCloakUtil]::SetWindowLong($cloakForm.Handle, $GWL_EXSTYLE, $style -bor $WS_EX_LAYERED -bor $WS_EX_TRANSPARENT)

Write-Host "`n========================================================" -ForegroundColor Cyan
Write-Host "   [CITADEL PRIVACY CLOAK ARMED]" -ForegroundColor Green
Write-Host "   Hotkey: [Ctrl + Alt + Space] to Toggle Cloak ON / OFF" -ForegroundColor Yellow
Write-Host "   Press [Ctrl + C] in this window to stop daemon." -ForegroundColor Gray
Write-Host "========================================================`n" -ForegroundColor Cyan

$VK_SPACE   = 0x20
$VK_CONTROL = 0x11
$VK_MENU    = 0x12
$isCloaked  = $false

try {
    while ($true) {
        [System.Windows.Forms.Application]::DoEvents()
        $ctrl  = [WinFormsCloakUtil]::GetAsyncKeyState($VK_CONTROL) -band 0x8000
        $alt   = [WinFormsCloakUtil]::GetAsyncKeyState($VK_MENU) -band 0x8000
        $space = [WinFormsCloakUtil]::GetAsyncKeyState($VK_SPACE) -band 0x8000

        if ($ctrl -and $alt -and $space) {
            $isCloaked = -not $isCloaked
            if ($isCloaked) {
                $cloakForm.Opacity = 0.85
                [Console]::Beep(1800, 70)
                Write-Host "[*] Privacy Cloak: ENGAGED" -ForegroundColor Cyan
            } else {
                $cloakForm.Opacity = 0.0
                [Console]::Beep(1200, 70)
                Write-Host "[*] Privacy Cloak: DISENGAGED" -ForegroundColor DarkYellow
            }
            Start-Sleep -Milliseconds 450
        }
        Start-Sleep -Milliseconds 35
    }
} finally {
    $cloakForm.Close()
    $cloakForm.Dispose()
    Write-Host "`n[+] Privacy Cloak cleanly disarmed." -ForegroundColor Yellow
}
