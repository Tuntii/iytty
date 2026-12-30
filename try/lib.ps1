$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Text; using System.Drawing; using System.Drawing.Imaging; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading;
public static class D {
  public struct R { public int L, T, Ri, B; }
  delegate bool E(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(E e, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr d, uint f);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  public static List<string> Windows(int pid) { var all = new List<string>(); EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) { var c = new StringBuilder(200); var t = new StringBuilder(500); GetClassNameW(h, c, 200); GetWindowTextW(h, t, 500); all.Add(h + "|" + c + "|" + t); } return true; }, IntPtr.Zero); return all; }
  public static void Press(params byte[] keys) { foreach (var k in keys) { keybd_event(k, 0, (uint)(k >= 0x21 && k <= 0x2E ? 1 : 0), UIntPtr.Zero); Thread.Sleep(20); } Array.Reverse(keys); foreach (var k in keys) { keybd_event(k, 0, (uint)(k >= 0x21 && k <= 0x2E ? 3 : 2), UIntPtr.Zero); Thread.Sleep(20); } Thread.Sleep(120); }
  public static void Type(IntPtr h, string s) { foreach (var c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(8); } Thread.Sleep(200); }
  public static Bitmap Shot(IntPtr h) { R r; GetWindowRect(h, out r); var b = new Bitmap(r.Ri - r.L, r.B - r.T, PixelFormat.Format32bppArgb); using (var g = Graphics.FromImage(b)) { var d = g.GetHdc(); PrintWindow(h, d, 2); g.ReleaseHdc(d); } return b; }
}
'@
[void][D]::SetProcessDPIAware()
New-Item -ItemType Directory -Force pics | Out-Null
$exe = "$PWD\iytty.exe"
$pics = "$PWD\pics"
$ctrl = 0x11; $shift = 0x10; $alt = 0x12; $tab = 0x09; $enter = 0x0D; $esc = 0x1B; $left = 0x25; $up = 0x26; $right = 0x27; $down = 0x28
function Say($s) { Write-Host ($s | Out-String).TrimEnd() }
function NewData([string]$name, [string]$settings) {
  $at = "$env:TEMP\$name-$(Get-Random)"; New-Item -ItemType Directory -Force $at | Out-Null
  if ($PSBoundParameters.ContainsKey('settings')) { New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; [IO.File]::WriteAllText("$at\iytty\settings.txt", $settings, (New-Object Text.UTF8Encoding $false)) }
  $env:APPDATA = $at; $at
}
$usual = "shell = cmd.exe /k prompt `$g`nupdates = off`ncursor-blink = off`nheart-animation = off`n"
function Win($p, [string]$class = 'iytty') { foreach ($i in 1..60) { Start-Sleep -Milliseconds 100; foreach ($w in [D]::Windows($p.Id)) { $x = $w.Split('|'); if ($x[1] -eq $class) { return [IntPtr][long]$x[0] } } }; [IntPtr]::Zero }
function Start-It([string[]]$a, [string]$exe2 = $exe, [string]$dir = $env:TEMP) {
  $o = @{ FilePath = $exe2; PassThru = $true; WorkingDirectory = $dir }; if ($a) { $o.ArgumentList = $a }
  $p = Start-Process @o; $null = $p.Handle; $h = Win $p; if ($h -ne [IntPtr]::Zero) { [void][D]::SetForegroundWindow($h) }; Start-Sleep -Milliseconds 1200; @($p, $h)
}
function Pic($h, $name) { $b = [D]::Shot($h); $b.Save("$pics\$name.png"); $b.Dispose() }
function Pixel($h, $x, $y) { $b = [D]::Shot($h); $c = $b.GetPixel($x, $y); $b.Dispose(); '#{0:x2}{1:x2}{2:x2}' -f $c.R, $c.G, $c.B }
function Terms($h) { $w = [Windows.Automation.AutomationElement]::FromHandle($h); @($w.FindAll('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl'))) }
function Txt($h, $i = 0) { $t = @(Terms $h); if ($t.Count -le $i) { return '<no term>' }; ($t[$i].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1) -replace '(\r?\n\s*)+$', '') }
function Sel($h, $i = 0) { $t = @(Terms $h); $s = @($t[$i].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).GetSelection()); if (-not $s) { return '<none>' }; $r = $s[0]; $line = $r.Clone(); $line.ExpandToEnclosingUnit([Windows.Automation.Text.TextUnit]::Line); "[$($r.GetText(-1))] in: $($line.GetText(-1).TrimEnd())" }
function Kids($p) { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Alive($p, $at, $when) { if ($p.HasExited) { Say "$when : GONE $($p.ExitCode)" }; if (Test-Path "$at\iytty\crash.txt") { Say "$when : CRASH"; Say (Get-Content "$at\iytty\crash.txt"); Remove-Item "$at\iytty\crash.txt" } }
function Stop-It($p) { if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force; Start-Sleep -Milliseconds 300 } }
