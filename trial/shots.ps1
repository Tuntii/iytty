# Real programs in the real window, as the display shows them.
param([string]$Exe, [string]$Out)
Add-Type -ReferencedAssemblies System.Drawing @'
using System; using System.Drawing; using System.Runtime.InteropServices;
public static class Shot {
  struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  public static IntPtr Find(int pid) { var h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) break; } return h; }
  public static void Take(IntPtr h, string to) { R r; GetWindowRect(h, out r); using (var b = new Bitmap(r.Ri - r.L, r.B - r.T)) { using (var g = Graphics.FromImage(b)) g.CopyFromScreen(r.L, r.T, 0, 0, b.Size); b.Save(to); } }
}
'@
New-Item -ItemType Directory -Force $Out, a2\iytty, look | Out-Null
Copy-Item d\plot.png look
$env:APPDATA = "$PWD\a2"
"cursor-blink = off" | Out-File -Encoding ascii a2\iytty\settings.txt
$chafa = (Get-ChildItem chafa -Recurse -Filter chafa.exe)[0].FullName
$yazi = (Get-ChildItem yazi -Recurse -Filter yazi.exe)[0].FullName
$env:YAZI_FILE_ONE = 'C:\Program Files\Git\usr\bin\file.exe'
$cases = [ordered]@{
  'chafa-auto' = "cmd.exe /k prompt `$g & `"$chafa`" -s 80x20 d\plot.png"
  'chafa-kitty' = "cmd.exe /k prompt `$g & `"$chafa`" -f kitty -s 80x20 d\plot.png"
  'yazi' = "`"$yazi`" look\plot.png"
}
foreach ($c in $cases.Keys) {
  $p = Start-Process $Exe -ArgumentList $cases[$c] -PassThru
  $h = [IntPtr]::Zero
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Shot]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Shot]::SetWindowPos($h, [IntPtr]::Zero, 10, 10, 0, 0, 5); [void][Shot]::SetForegroundWindow($h)
  Start-Sleep 7; [Shot]::Take($h, "$PWD\$Out\$c.png"); if (-not $p.HasExited) { $p.Kill() }
}
