param([string]$Exe, [string]$Name, [int]$Tabs)
$ErrorActionPreference = 'Stop'; $dir = $env:TEMP + '\iytty-looks'; New-Item -ItemType Directory -Force "$dir\pics" | Out-Null; $log = "$dir\$Name.log"; Remove-Item $log -ErrorAction SilentlyContinue
function Say($s) { $s | Out-File -Append -Encoding utf8 $log }
try {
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
  public static int Colours(Bitmap a) { var s = new System.Collections.Generic.HashSet<int>(); for (int y = 0; y < a.Height; y += 2) for (int x = 0; x < a.Width; x += 2) s.Add(a.GetPixel(x, y).ToArgb()); return s.Count; }
}
'@
[void][Ten]::SetProcessDPIAware()
$at = "$dir\data-$Name"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
"shell = cmd.exe /k prompt `$g`nconfirm-close = off`nupdates = off`nbell = off`nnotifications = off`ncursor-blink = off`nheart-animation = off`nwindow-columns = 100`nwindow-rows = 28`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$e = [char]27; $lines = foreach ($i in 1..120) { "$e[3$($i % 8)mline $i$e[0m $([char]0xE7)ay oca$([char]0x11F)$([char]0x131) $([char]0x6F22)$([char]0x5B57) $([char]::ConvertFromUtf32(0x1F389)) $([char]::ConvertFromUtf32(0x1F680)) $e[1mbold$e[0m $e[4$($i % 8)m back $e[0m $('text ' * ($i % 9))" }
[IO.File]::WriteAllLines("$at\text.txt", $lines, (New-Object Text.UTF8Encoding $false))
$env:APPDATA = $at; $p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -WorkingDirectory $at -PassThru; $held = $p.Handle
foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Ten]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
Start-Sleep 2; Say "$((Get-CimInstance Win32_OperatingSystem).Caption), $($p.Path), window $h"
[Ten]::Type($h, "chcp 65001 >nul & cls & type text.txt`r"); Start-Sleep 2
function Whole { $r = New-Object Ten+R; [void][Ten]::GetWindowRect($h, [ref]$r); $w = $r.Ri - $r.L; $t = $r.B - $r.T; [void][Ten]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, $w, $t + 1, 0x16); Start-Sleep -Milliseconds 400; [void][Ten]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, $w, $t, 0x16); Start-Sleep -Milliseconds 700 }
Whole; $a = [Ten]::Shot($h); $a.Save("$dir\pics\$Name-text.png"); Say "colours in the picture: $([Ten]::Colours($a))"
# Up and down by the wheel, then new lines: only what changed is drawn. Then all of it anew: is it the same?
foreach ($i in 1..12) { [Ten]::Wheel($h, 1) }; Start-Sleep -Milliseconds 200; $s = [Ten]::Shot($h); $s.Save("$dir\pics\$Name-scrolled.png"); Say "scrolled, pixels that changed: $([Ten]::Differ($a, $s))"
foreach ($i in 1..12) { [Ten]::Wheel($h, -1) }; Start-Sleep 4; $b = [Ten]::Shot($h); Say "back again, pixels that differ: $([Ten]::Differ($a, $b))"
[Ten]::Type($h, "echo one& echo two& echo three`r"); Start-Sleep 1; $b = [Ten]::Shot($h); Whole; $c = [Ten]::Shot($h); $c.Save("$dir\pics\$Name-lines.png"); Say "after new lines, against drawn anew: $([Ten]::Differ($b, $c))"
if ($Tabs) {
  $w = [Windows.Automation.AutomationElement]::FromHandle($h); $r = New-Object Ten+R; [void][Ten]::GetWindowRect($h, [ref]$r)
  $plus = $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), 'New tab'))
  $c0 = [Diagnostics.Stopwatch]::StartNew(); foreach ($i in 1..($Tabs + 1)) { $q = $plus.Current.BoundingRectangle; [Ten]::Click($h, [int]($q.X + $q.Width / 2 - $r.L), [int]($q.Y + $q.Height / 2 - $r.T)); Start-Sleep -Milliseconds 120 }; Start-Sleep 2
  $kids = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)"); Say "asked for $($Tabs + 2), open: $($kids.Count), after $([int]$c0.Elapsed.TotalSeconds) s"
  [Ten]::Type($h, "echo last> last.txt`r"); Start-Sleep 1; Say "the last one runs a command: $(Test-Path "$at\last.txt") (or in $((Get-ChildItem $at -Recurse -Filter last.txt).FullName))"
  $d = [Ten]::Shot($h); $d.Save("$dir\pics\$Name-tabs.png")
}
$kids = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").ProcessId
[void][Ten]::PostMessageW($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero); $gone = $p.WaitForExit(30000); Start-Sleep 2
Say "closed: $gone with $($p.ExitCode), shells left: $(@(Get-Process -Id $kids -ErrorAction SilentlyContinue).Count), crash: $(Test-Path "$at\iytty\crash.txt")"
} catch { Say "ERROR $_ $($_.ScriptStackTrace)" } finally { if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
Get-Content $log
