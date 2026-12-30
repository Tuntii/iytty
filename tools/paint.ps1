# Not to be merged. Is what is drawn step by step the same as all of it drawn anew, with other looks?
param([string]$Exe, [string]$Name, [string]$Looks, [switch]$Split)
$ErrorActionPreference = 'Stop'; $dir = "$env:TEMP\iytty-paint"; New-Item -ItemType Directory -Force "$dir\pics", "$dir\data\iytty" | Out-Null; $at = "$dir\data"
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase, System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Threading;
public static class Ten {
  public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr a, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
  [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr d, uint f);
  public static IntPtr Find(int pid) { var h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid) break; } return h; }
  public static void Type(IntPtr h, string s) { foreach (var c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  public static void Click(IntPtr h, int x, int y) { var l = (IntPtr)(y << 16 | x); PostMessageW(h, 0x200, IntPtr.Zero, l); PostMessageW(h, 0x201, (IntPtr)1, l); PostMessageW(h, 0x202, IntPtr.Zero, l); }
  public static void Wheel(IntPtr h, int n) { R r; GetWindowRect(h, out r); PostMessageW(h, 0x20A, (IntPtr)(n * 120 << 16), (IntPtr)((r.T + 200) << 16 | (r.L + 200) & 0xFFFF)); Thread.Sleep(60); }
  public static Bitmap Shot(IntPtr h) { R r; GetWindowRect(h, out r); var b = new Bitmap(r.Ri - r.L, r.B - r.T, PixelFormat.Format32bppArgb); using (var g = Graphics.FromImage(b)) { var d = g.GetHdc(); PrintWindow(h, d, 2); g.ReleaseHdc(d); } return b; }
  public static int Differ(Bitmap a, Bitmap b) { if (a.Size != b.Size) return -1; int n = 0; for (int y = 0; y < a.Height; y++) for (int x = 0; x < a.Width; x++) if ((a.GetPixel(x, y).ToArgb() & 0xFFFFFF) != (b.GetPixel(x, y).ToArgb() & 0xFFFFFF)) n++; return n; }
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  public static void Drag(IntPtr h, int x, int y, int x2, int y2) { R r; GetWindowRect(h, out r); SetCursorPos(r.L + x, r.T + y); Thread.Sleep(50); mouse_event(2, 0, 0, 0, UIntPtr.Zero); for (int i = 1; i <= 10; i++) { SetCursorPos(r.L + x + (x2 - x) * i / 10, r.T + y + (y2 - y) * i / 10); Thread.Sleep(15); } mouse_event(4, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(100); SetCursorPos(0, 0); Thread.Sleep(300); }
  public static void Keys(params byte[] k) { foreach (var b in k) { keybd_event(b, 0, 0, UIntPtr.Zero); Thread.Sleep(10); } Array.Reverse(k); foreach (var b in k) { keybd_event(b, 0, 2, UIntPtr.Zero); Thread.Sleep(10); } Thread.Sleep(60); }
  public static string Where(Bitmap a, Bitmap b) { int l = 9999, t = 9999, r = -1, m = -1; for (int y = 0; y < a.Height; y++) for (int x = 0; x < a.Width; x++) if ((a.GetPixel(x, y).ToArgb() & 0xFFFFFF) != (b.GetPixel(x, y).ToArgb() & 0xFFFFFF)) { l = Math.Min(l, x); t = Math.Min(t, y); r = Math.Max(r, x); m = Math.Max(m, y); } return l + "," + t + " to " + r + "," + m; }
  public static int Colours(Bitmap a) { var s = new System.Collections.Generic.HashSet<int>(); for (int y = 0; y < a.Height; y += 2) for (int x = 0; x < a.Width; x += 2) s.Add(a.GetPixel(x, y).ToArgb()); return s.Count; }
}
'@
[void][Ten]::SetProcessDPIAware(); $bad = 0
"confirm-close = off`nupdates = off`nbell = off`nnotifications = off`ncursor-blink = off`nheart = off`nscroll-bar = off`nwindow-columns = 100`nwindow-rows = 28`n$($Looks -replace ';', "`n")`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$env:APPDATA = $at; $py = (Get-Command python).Source; $p = Start-Process $Exe -ArgumentList "`"$py`" `"$PSScriptRoot\paint.py`" `"$at`"" -WorkingDirectory $at -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Ten]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Ten]::SetForegroundWindow($h); Start-Sleep 2; $script:k = 0
  function Go { New-Item "$at\go$k" | Out-Null; foreach ($i in 1..200) { if (Test-Path "$at\done$k") { break }; Start-Sleep -Milliseconds 25 }; Start-Sleep -Milliseconds 250; $script:what = Get-Content "$at\done$k"; $script:k++ }
  function Whole { $r = New-Object Ten+R; [void][Ten]::GetWindowRect($h, [ref]$r); $w = $r.Ri - $r.L; $t = $r.B - $r.T; [void][Ten]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, $w, $t + 1, 0x16); Start-Sleep -Milliseconds 250; [void][Ten]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, $w, $t, 0x16); Start-Sleep -Milliseconds 400 }
  function Same([string]$n) { $a = [Ten]::Shot($h); Whole; $b = [Ten]::Shot($h); $d = [Ten]::Differ($a, $b); if ($d -eq 0) { "ok   ${Name}: $n" } else { $script:bad++; $f = "$dir\pics\$Name-$($n -replace '\W', '_')"; $a.Save("$f-steps.png"); $b.Save("$f-anew.png"); "FAIL ${Name}: $n, $d pixels, $([Ten]::Where($a, $b))" } }
  Whole; if ($Split) { [Ten]::Keys(0x12, 0x10, 0x44); Start-Sleep 5; [Ten]::Keys(0x12, 0x25); Start-Sleep 1; Whole }
  foreach ($i in 0..13) { Go; Same $what }
  [Ten]::Shot($h).Save("$dir\pics\$Name-all.png")
  foreach ($i in 1..4) { [Ten]::Wheel($h, 1) }; Start-Sleep -Milliseconds 600; Same 'scrolled up'; Go; Same 'new lines while scrolled up'; foreach ($i in 1..9) { [Ten]::Wheel($h, -1) }; Start-Sleep -Milliseconds 600; Same 'down again'
  [Ten]::Drag($h, 90, 180, 330, 330); Same 'selected'; Go; Same 'new lines with a selection'
  [Ten]::Keys(0x11, 0x10, 0x46); Start-Sleep -Milliseconds 500; foreach ($c in 0x4C, 0x49, 0x4E) { [Ten]::Keys($c) }; Start-Sleep -Milliseconds 500; Same 'found'; Go; Same 'new lines with the find bar'; [Ten]::Shot($h).Save("$dir\pics\$Name-find.png"); [Ten]::Keys(0x1B); Start-Sleep -Milliseconds 400; Same 'the bar is shut'; Go; Same 'lines after it'
  if ($p.HasExited -or (Test-Path "$at\iytty\crash.txt")) { $bad++; "FAIL ${Name}: it crashed" }
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if ($bad) { throw "$bad failed" }
