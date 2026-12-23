# With a taskbar that hides, does it come back over a maximized iytty when the mouse is at its side?
# It takes the mouse and the taskbar's settings: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Bar {
  struct Data { public int size; public IntPtr hwnd; public uint message, side; public int left, top, right, bottom; public IntPtr more; }
  public struct Rect { public int left, top, right, bottom; }
  [DllImport("shell32.dll")] static extern UIntPtr SHAppBarMessage(uint what, ref Data d);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowW(string c, string t);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e);
  [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  static IntPtr Taskbar { get { return FindWindowW("Shell_TrayWnd", null); } }
  public static void Hide(bool on) { var d = new Data(); d.size = Marshal.SizeOf(d); d.hwnd = Taskbar; d.more = (IntPtr)(on ? 1 : 2); SHAppBarMessage(10, ref d); Thread.Sleep(2000); }
  // How much of it is on the display, with the mouse there.
  public static int Seen(int x, int y) { for (int i = 3; i >= 0; i--) { SetCursorPos(x, y - 8 * i); mouse_event(1, 0, 1, 0, UIntPtr.Zero); Thread.Sleep(60); } Thread.Sleep(1500); Rect r; GetWindowRect(Taskbar, out r); return Math.Min(GetSystemMetrics(1), r.bottom) - r.top; }
  public static int Bottom { get { return GetSystemMetrics(1) - 1; } }
}
'@
[void][Bar]::SetProcessDPIAware(); [Bar]::Hide($true)
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k' -WindowStyle Maximized -PassThru
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  [void][Bar]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep 2
  $away = [Bar]::Seen(700, 400); $there = [Bar]::Seen(700, [Bar]::Bottom)
  "the taskbar shows $away pixels, and $there with the mouse at the display's side"
  if ($there -lt 20) { throw 'the taskbar does not come back' }
  if ($away -ge 20) { throw 'the taskbar did not hide' }
} finally { Stop-Process -Id $p.Id -Force; [Bar]::Hide($false) }
