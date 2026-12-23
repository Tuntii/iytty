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
# How many pixels of the taskbar are seen, and whether it is over the window there.
function Seen { $r = Top-Of $tray; [Math]::Min(1080, $r.B) - [Math]::Max(0, $r.T) }
function Try-It([string]$name) {
  Point-At 900 500; Rest 1500; $before = Seen; Shot-All "h-$name-1"
  foreach ($y in 1060, 1070, 1078, 1079, 1079, 1079) { Point-At 900 $y }; Rest 1500; $after = Seen; Shot-All "h-$name-2"
  Point-At 900 500; Rest 1500; "$name`: $before pixels, with the mouse at the edge $after, then $(Seen)"
  $after -gt 20
}
function Shot-All([string]$name) { [M]::Shot("$out\$name.png", 0, 0, 1920, 1080) }
Hide-Bar 1
$r = Top-Of $tray; "taskbar now $($r.L),$($r.T) $($r.Ri),$($r.B)"
$np = Start-Process notepad -PassThru -WindowStyle Maximized; Rest 4000; $np.Refresh(); "control $($np.MainWindowHandle)"; [M]::SetForegroundWindow($np.MainWindowHandle) | Out-Null
$c = Try-It 'control'; $c[0]; Stop-Process -Id $np.Id -Force; Rest 500
Open-It 'cmd.exe /k "prompt $g$s"' ''; [M]::ShowWindow($h, 3) | Out-Null; Rest 1200
$r = Top-Of $h; $q = New-Object M+R; [M]::GetClientRect($h, [ref]$q) | Out-Null; "iytty $($r.L),$($r.T) $($r.Ri),$($r.B), inside $($q.Ri)x$($q.B)"
$i = Try-It 'iytty'; $i[0]; Check 'the taskbar comes back' $i[-1] $true
# As full as it can be, the last row at the display's edge.
[M]::ShowWindow($h, 9) | Out-Null; Rest 800; [M]::ShowWindow($h, 3) | Out-Null; Rest 1000; $i = Try-It 'again'; $i[0]; Check 'once more' $i[-1] $true
Close-It; Hide-Bar 2; "$bad failed"; exit $bad
