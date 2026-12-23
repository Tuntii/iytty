# Whether the window keeps its columns and rows when the display's scale changes, and fits on it.
# It changes the scale of the display: not for a PC that somebody works at.
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Scale {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] static extern bool SystemParametersInfoW(uint a, uint n, out R r, uint f);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] h);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(int[] h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettingsW(byte[] m, uint f);
  // A DEVMODEW: its size is at 68, how wide and how high at 172.
  public static bool Mode(int w, int h) { byte[] m = new byte[220]; m[68] = 220; for (int i = 0; EnumDisplaySettingsW(null, i, m); i++) if (BitConverter.ToInt32(m, 172) == w && BitConverter.ToInt32(m, 176) == h && ChangeDisplaySettingsW(m, 0) == 0) return true; return false; }
  public static void Aware() { SetProcessDpiAwarenessContext((IntPtr)(-4)); }
  public static IntPtr Find(int pid) { IntPtr h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) return h; } return h; }
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  public static R Rect(IntPtr h) { R r; GetWindowRect(h, out r); return r; }
  public static R Room() { R r; SystemParametersInfoW(0x30, 0, out r, 0); return r; }
  // Steps of the display's scale from the one Windows would choose; as its own settings do it.
  public static int Set(int step) {
    int p, m; GetDisplayConfigBufferSizes(2, out p, out m); byte[] ps = new byte[72 * p], ms = new byte[64 * m]; QueryDisplayConfig(2, ref p, ps, ref m, ms, IntPtr.Zero);
    int lo = BitConverter.ToInt32(ps, 0), hi = BitConverter.ToInt32(ps, 4), id = BitConverter.ToInt32(ps, 8);
    int[] g = { -3, 32, lo, hi, id, 0, 0, 0 }; DisplayConfigGetDeviceInfo(g);
    return DisplayConfigSetDeviceInfo(new int[] { -4, 24, lo, hi, id, g[5] + step });
  }
}
'@
[Scale]::Aware(); $script:bad = 0
if (-not [Scale]::Mode(1920, 1080)) { throw 'no display of 1920 x 1080' }
function Check($what, $got, $want) { if ("$got" -eq "$want") { "ok   $what`: $got" } else { $script:bad++; "FAIL $what`: got $got, want $want" } }
$at = "$env:TEMP\iytty_scale"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
function Open-It { $p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -WorkingDirectory $at -PassThru; foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Scale]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }; Start-Sleep -Milliseconds 700; @{ p = $p; h = $h } }
function Size($o) { $r = [Scale]::Rect($o.h); "$($r.Ri - $r.L)x$($r.B - $r.T)" }
$script:n = 0
function Cells($o) { $script:n++; [Scale]::Type($o.h, "mode con > $($script:n).txt`r"); Start-Sleep 1; $m = [regex]::Matches((Get-Content "$at\$($script:n).txt" -Raw), ':\s+(\d+)'); "$($m[1].Groups[1].Value) by $($m[0].Groups[1].Value)" }
if ([Scale]::Set(0) -ne 0) { throw 'the scale cannot be changed' }; Start-Sleep 2
$it = Open-It; $first = Size $it; $cells = Cells $it; "at 100%: $first, $cells"
foreach ($step in 1, 2, 1, 0, 2, 0) {
  [void][Scale]::Set($step); Start-Sleep 2
  $new = Open-It; $scale = 100 + 25 * $step
  Check "at $scale% as large as a new one" (Size $it) (Size $new)
  Check "at $scale% columns and rows" (Cells $it) $cells
  Stop-Process -Id $new.p.Id -Force
}
Check 'back at 100%' (Size $it) $first
Stop-Process -Id $it.p.Id -Force
# At 175% the usual size is more than this display has.
[void][Scale]::Set(3); Start-Sleep 2
$new = Open-It; $r = [Scale]::Rect($new.h); $room = [Scale]::Room()
Check 'a new one is all on the display' ($r.L -ge $room.L -and $r.T -ge $room.T -and $r.Ri -le $room.Ri -and $r.B -le $room.B) $true
"at 175%: $(Size $new) at $($r.L),$($r.T) of $($room.Ri - $room.L)x$($room.B - $room.T), $(Cells $new)"
Stop-Process -Id $new.p.Id -Force; [void][Scale]::Set(0)
"$script:bad failed"; exit $script:bad
