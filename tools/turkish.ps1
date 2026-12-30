# Not to be merged. Real keys of a Turkish keyboard, by their places: letters, AltGr, accents and iytty's own keys.
param([string]$Exe, [string]$Layout = '0000041F', [string]$Shell = 'cmd')
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class K {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr a, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr LoadKeyboardLayoutW(string n, uint f);
  [DllImport("user32.dll")] public static extern IntPtr GetKeyboardLayout(uint t);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern short VkKeyScanExW(char c, IntPtr l);
  [DllImport("user32.dll")] static extern uint MapVirtualKeyExW(uint c, uint t, IntPtr l);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  public static IntPtr Layout;
  public static IntPtr Find(int pid) { var h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) break; } return h; }
  public static bool Use(IntPtr h, string n) { Layout = LoadKeyboardLayoutW(n, 0x81); PostMessageW(h, 0x50, IntPtr.Zero, Layout); Thread.Sleep(700); uint p; return GetKeyboardLayout(GetWindowThreadProcessId(h, out p)) == Layout; }
  static void Do(int scan, bool ext, bool up) { keybd_event(0, (byte)scan, (uint)(8 | (ext ? 1 : 0) | (up ? 2 : 0)), UIntPtr.Zero); Thread.Sleep(12); }
  const int Shift = 0x2A, Ctrl = 0x1D, Alt = 0x38;
  public static void Scan(int scan, bool shift, bool ctrl, bool alt, bool altgr) {
    if (ctrl) Do(Ctrl, false, false); if (alt) Do(Alt, false, false); if (altgr) Do(Alt, true, false); if (shift) Do(Shift, false, false);
    Do(scan, false, false); Do(scan, false, true);
    if (shift) Do(Shift, false, true); if (altgr) Do(Alt, true, true); if (alt) Do(Alt, false, true); if (ctrl) Do(Ctrl, false, true);
  }
  // The key that types c, with what it needs, and more held. False: this keyboard has none.
  public static bool Press(char c, bool ctrl, bool alt) {
    short v = VkKeyScanExW(c, Layout); if (v == -1) return false; int scan = (int)MapVirtualKeyExW((uint)(v & 0xFF), 0, Layout), s = v >> 8; bool gr = (s & 6) == 6;
    Scan(scan, (s & 1) != 0, ctrl, alt, gr); return true;
  }
  // The key alone, with these held: for shortcuts of a letter.
  public static void Chord(char c, bool shift, bool ctrl, bool alt) { short v = VkKeyScanExW(c, Layout); Scan((int)MapVirtualKeyExW((uint)(v & 0xFF), 0, Layout), shift, ctrl, alt, false); }
}
'@
$bad = 0; function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $Layout ${Shell}: $what" } else { $script:bad++; "FAIL $Layout ${Shell}: $what`n  got:  $got  ($((("$got".ToCharArray() | ForEach-Object { '{0:X}' -f [int]$_ }) -join ' ')))`n  want: $want" } }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$at = "$env:TEMP\iytty-tr"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"updates = off`nconfirm-close = off`ncursor-blink = off`nwindow-columns = 90`nwindow-rows = 24`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$run, $note = switch ($Shell) { 'cmd' { 'cmd.exe /k prompt $g', 'rem ' } 'powershell' { 'powershell.exe -NoLogo -NoProfile', '# ' } 'pwsh' { 'pwsh.exe -NoLogo -NoProfile', '# ' } 'bash' { '"C:\Program Files\Git\bin\bash.exe" --norc -i', '# ' } }
$p = Start-Process $Exe -ArgumentList $run -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [K]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][K]::SetForegroundWindow($h); Start-Sleep $(if ($Shell -eq 'cmd') { 2 } else { 7 })
  Check 'the keyboard is Turkish' ([K]::Use($h, $Layout)) $true; Check 'in front' ([K]::GetForegroundWindow() -eq $h) $true
  $w = [Windows.Automation.AutomationElement]::FromHandle($h)
  function Panes { @($w.FindAll('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl'))) }
  function Text { (Panes)[0].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1) }
  function Last { $l = @((Text) -split "`r?`n" | Where-Object { $_.Trim() }); $l[-1] -replace '^.*?(rem|#) ' }
  function Send-Text([string]$s) { foreach ($c in $s.ToCharArray()) { if (-not [K]::Press($c, $false, $false)) { "     no key for '$c'" } } }
  function Line([string]$what, [string]$s) { Send-Text "$note$s"; Start-Sleep -Milliseconds 700; Check $what (Last) $s; [K]::Scan(0x1C, $false, $false, $false, $false); Start-Sleep -Milliseconds 500 }
  $x = { param([int[]]$c) -join ($c | ForEach-Object { [char]$_ }) }
  Line 'small letters' "pijamal$(& $x 0x131) hasta ya$(& $x 0x11F,0x131)z $(& $x 0x15F)of$(& $x 0xF6)re $(& $x 0xE7)abucak g$(& $x 0xFC)vendi"
  Line 'large letters' "$(& $x 0x130)I$(& $x 0x11E,0xDC,0x15E,0xD6,0xC7)QWX"
  Line 'AltGr' "@#`$[]{}\|~$(& $x 0x20AC)"
  if ($Layout -eq '0000041F') { Line 'the lira' "$(& $x 0x20BA)" }
  Line 'other signs' "a.b,c;d:e<f>g*h?i-j_k=l'm!n%o&p/q(r)s+t"
  # An accent waits for its letter: ^ is a dead key.
  $s = [K]; Send-Text $note; $hat = if ($Layout -eq '0000041F') { 0x04 } else { 0x04 }
  [K]::Scan($hat, $true, $false, $false, $false); Send-Text 'a'; [K]::Scan($hat, $true, $false, $false, $false); Send-Text 'i'; Send-Text ' x'; Start-Sleep -Milliseconds 700; Check 'an accent and its letter' (Last) "$(& $x 0xE2,0xEE) x"
  [K]::Scan(0x1C, $false, $false, $false, $false); Start-Sleep -Milliseconds 400
  # iytty's own.
  function Wide { $r = (Panes)[0].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange; $b = (Panes)[0].Current.BoundingRectangle; [int]$b.Width }
  function Has([string]$n) { $null -ne $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $n)) }
  $was = (Panes).Count; [void][K]::Press('+', $false, $true); Start-Sleep -Milliseconds 1200; Check 'Alt+Shift and + splits to the right' ((Panes).Count - $was) 1
  $was = (Panes).Count; [K]::Chord('-', $true, $false, $true); Start-Sleep -Milliseconds 1200; Check 'Alt+Shift and - splits below' ((Panes).Count - $was) 1
  [K]::Chord('w', $true, $true, $false); Start-Sleep -Milliseconds 900; [K]::Chord('w', $true, $true, $false); Start-Sleep -Milliseconds 900; Check 'Ctrl+Shift+W closes them' (Panes).Count 1
  $a = (Text).Length; Send-Text "$note"; $t = (Panes)[0].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
  function Cell { $q = $t.GetVisibleRanges()[0]; $q.MoveEndpointByRange('End', $q, 'Start'); [void]$q.MoveEndpointByUnit('End', 'Character', 1); $b = $q.GetBoundingRectangles(); if ($b.Count) { [Math]::Round($b[0].Height) } else { 'none' } }
  $c0 = Cell; [void][K]::Press('+', $true, $false); Start-Sleep -Milliseconds 600; $c1 = Cell; [K]::Chord('-', $false, $true, $false); Start-Sleep -Milliseconds 600; $c2 = Cell; "     a letter is $c0, $c1, $c2 high"
  Check 'Ctrl and + makes the text larger' ($c1 -gt $c0) $true; Check 'Ctrl and - smaller again' ($c2 -eq $c0) $true
  Check 'and they type nothing' (Last).Trim() ''
  $n = @($w.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition)).Count; [K]::Chord(',', $false, $true, $false); Start-Sleep -Milliseconds 1200; $m = @($w.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition)).Count
  Check 'Ctrl and , opens the settings' ($m -gt $n + 5) $true
  Check 'no crash' "$($p.HasExited) $(Test-Path "$at\iytty\crash.txt")" 'False False'
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if ($bad) { throw "$bad failed" }
