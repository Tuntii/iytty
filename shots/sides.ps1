. "$PSScriptRoot\lib.ps1"
# A taskbar that hides itself: does it come back over a maximized window when the mouse goes to its edge?
Add-Type -Namespace W -Name T -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct D { public int size; public IntPtr h; public uint msg, edge; public int l, t, r, b; public IntPtr lp; }
[DllImport("shell32.dll")] public static extern UIntPtr SHAppBarMessage(uint m, ref D d);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);
[DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e);
[DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(long p);
'@
$tray = [W.T]::FindWindowW('Shell_TrayWnd', $null); "taskbar $tray"
function Hide-Bar([int]$on) { $d = New-Object W.T+D; $d.size = 48; $d.h = $tray; $d.lp = [IntPtr]$on; [W.T]::SHAppBarMessage(10, [ref]$d) | Out-Null; Rest 1500; "state $([W.T]::SHAppBarMessage(4, [ref]$d))" }
function Top-Of([IntPtr]$w) { $r = New-Object M+R; [M]::GetWindowRect($w, [ref]$r) | Out-Null; $r }
function Point-At([int]$x, [int]$y) { [M]::SetCursorPos($x, $y) | Out-Null; [W.T]::mouse_event(1, 0, 1, 0, [UIntPtr]::Zero); Rest 60 }
function Shot-All([string]$name) { [M]::Shot("$out\$name.png", 0, 0, 1920, 1080) }
function Seen { $r = Top-Of $tray; "$([Math]::Min(1920, $r.Ri) - [Math]::Max(0, $r.L))x$([Math]::Min(1080, $r.B) - [Math]::Max(0, $r.T))" }
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
$at = @{ left = 0; top = 1; right = 2; bottom = 3 }; $to = @{ left = 0, 500; top = 900, 0; right = 1919, 500; bottom = 900, 1079 }; $from = @{ left = 1, 0; top = 0, 1; right = -1, 0; bottom = 0, -1 }
foreach ($side in 'left', 'top', 'right', 'bottom') {
  $b = (Get-ItemProperty $key).Settings; $b[12] = $at[$side]; $b[8] = $b[8] -bor 1; Set-ItemProperty $key Settings ([byte[]]$b)
  Stop-Process -Name explorer -Force; Start-Sleep 6; if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer; Start-Sleep 5 }
  $tray = [W.T]::FindWindowW('Shell_TrayWnd', $null)
  Open-It 'cmd.exe /k "prompt $g$s"' ''; [M]::ShowWindow($h, 3) | Out-Null; [M]::SetForegroundWindow($h) | Out-Null; Rest 1200
  $q = New-Object M+R; [M]::GetClientRect($h, [ref]$q) | Out-Null
  Point-At 900 500; Rest 1500; $before = Seen
  foreach ($i in 20, 10, 2, 0, 0, 0) { Point-At ($to[$side][0] + $i * $from[$side][0]) ($to[$side][1] + $i * $from[$side][1]) }; Rest 1500; $after = Seen; Shot-All "e-$side"
  "$side`: iytty inside $($q.Ri)x$($q.B), taskbar $before, with the mouse there $after"; Check "$side comes back" ($before -ne $after) $true
  Close-It
}
"$bad failed"; exit $bad
