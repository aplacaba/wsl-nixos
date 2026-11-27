# WSL2 - Launch Emacs (NixOS-WSL) on VcXsrv.

$vcxsrv = "C:\Program Files\VcXsrv\vcxsrv.exe"

if (-not (Get-Process vcxsrv -ErrorAction SilentlyContinue)) {
    Write-Host "VcXsrv is not running. Starting it..." -ForegroundColor Yellow
    Start-Process $vcxsrv -ArgumentList ":0 -multiwindow -clipboard -wgl -ac"
    Start-Sleep -Seconds 2
} else {
    Write-Host "VcXsrv is already running." -ForegroundColor Green
}

# VcXsrv doesn't recognise some Windows layouts (e.g. the built-in Colemak) and
# falls back to US QWERTY, so map the active Windows layout to an XKB variant
# and let emacs-gui apply it.  Unlisted layouts get plain US -- which is also
# right for a keyboard that remaps in firmware (Kinesis + Windows US layout).
Add-Type -Namespace Win32 -Name Kbd -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern bool GetKeyboardLayoutNameW(System.Text.StringBuilder name);
'@
$klid = New-Object System.Text.StringBuilder 9
[Win32.Kbd]::GetKeyboardLayoutNameW($klid) | Out-Null

$variants = @{
    "00060409" = "colemak"   # Colemak (built into Windows 11)
    "00010409" = "dvorak"    # United States-Dvorak
}
$variant = $variants["$klid"]
Write-Host "Windows layout $klid -> XKB variant '$variant'"

# VcXsrv isn't DPI-aware, so the pointer is drawn at its real pixel size while
# everything else is scaled up, and Windows crops it to the cursor size a
# DPI-unaware app gets (normally 32x32).  Scale the X cursor with Windows' DPI
# (24px at 100%) but no bigger than that limit, and hand it to WSL via WSLENV.
Add-Type -Namespace Win32 -Name Metrics -MemberDefinition @'
[DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr ctx);
[DllImport("user32.dll")] public static extern int GetSystemMetrics(int index);
'@
$prev = [Win32.Metrics]::SetThreadDpiAwarenessContext([IntPtr](-1))   # DPI_AWARENESS_CONTEXT_UNAWARE
$maxCursor = [Win32.Metrics]::GetSystemMetrics(13)                    # SM_CXCURSOR as VcXsrv sees it
[Win32.Metrics]::SetThreadDpiAwarenessContext($prev) | Out-Null
if ($maxCursor -le 0) { $maxCursor = 32 }

$dpi = (Get-ItemProperty "HKCU:\Control Panel\Desktop\WindowMetrics" -Name AppliedDPI -ErrorAction SilentlyContinue).AppliedDPI
if (-not $dpi) { $dpi = 96 }
$env:XCURSOR_SIZE = [string][Math]::Min([int](24 * $dpi / 96), $maxCursor)
$env:WSLENV = (@($env:WSLENV, "XCURSOR_SIZE") | Where-Object { $_ }) -join ":"
Write-Host "Windows DPI $dpi, max cursor $maxCursor -> XCURSOR_SIZE $env:XCURSOR_SIZE"

# emacs-gui (bin/emacs-gui) sets the keymap, works out the host IP for DISPLAY
# and starts Emacs via `systemd-run --user`, so Emacs outlives this wsl.exe call.
$emacsGui = "/run/current-system/sw/bin/emacs-gui"
if ($variant) {
    wsl.exe -d NixOS --exec $emacsGui $variant
} else {
    wsl.exe -d NixOS --exec $emacsGui
}
