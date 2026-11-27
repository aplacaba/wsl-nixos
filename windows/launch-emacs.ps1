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

# emacs-gui (bin/emacs-gui) sets the keymap, works out the host IP for DISPLAY
# and starts Emacs via `systemd-run --user`, so Emacs outlives this wsl.exe call.
$emacsGui = "/run/current-system/sw/bin/emacs-gui"
if ($variant) {
    wsl.exe -d NixOS --exec $emacsGui $variant
} else {
    wsl.exe -d NixOS --exec $emacsGui
}
