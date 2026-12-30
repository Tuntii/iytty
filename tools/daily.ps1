# Not to be merged. Programs that developers open every day, with real keys: cmd, powershell, far.
param([string]$Exe, [string]$Program)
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
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern short VkKeyScanExW(char c, IntPtr l);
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
  public static void Far(int scan) { Do(scan, true, false); Do(scan, true, true); }
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int g, uint f);
  public static void Size(IntPtr h, int w, int g) { SetWindowPos(h, IntPtr.Zero, 0, 0, w, g, 0x16); }
  // The key alone, with these held: for shortcuts of a letter.
  public static void Chord(char c, bool shift, bool ctrl, bool alt) { short v = VkKeyScanExW(c, Layout); Scan((int)MapVirtualKeyExW((uint)(v & 0xFF), 0, Layout), shift, ctrl, alt, false); }
}
'@

$bad = 0; function Check($what, $ok) { if ($ok) { "ok   ${Program}: $what" } else { $script:bad++; "FAIL ${Program}: $what"; Show } }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$at = "$env:TEMP\iytty-daily"; New-Item -ItemType Directory -Force "$at\iytty", "$at\work" | Out-Null; $env:APPDATA = $at
"updates = off`nconfirm-close = off`ncursor-blink = off`nwindow-columns = 90`nwindow-rows = 24`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
Set-Location "$at\work"; $tr = -join ([char[]](0x15F, 0x131, 0x11F)); $smile = [char]::ConvertFromUtf32(0x1F600)
if ($Program -eq 'nvim') { curl.exe -fsSL --retry 5 -o n.zip https://github.com/neovim/neovim/releases/download/v0.11.4/nvim-win64.zip; Expand-Archive n.zip .; $env:Path = "$PWD\nvim-win64\bin;$env:Path" }
if ($Program -eq 'edit') { if (-not (Get-Command edit.exe -ErrorAction SilentlyContinue)) { curl.exe -fsSL --retry 5 -o e.zip https://github.com/microsoft/edit/releases/download/v1.2.0/edit-1.2.0-x86_64-windows.zip; Expand-Archive e.zip e; $env:Path = "$((Get-ChildItem e -Recurse -Filter edit.exe | Select-Object -First 1).DirectoryName);$env:Path" } }
if ($Program -eq 'git') { git init -q r; Set-Location r; git config user.name t; git config user.email t@t.invalid; git config core.autocrlf false; [IO.File]::WriteAllText("$PWD\a.txt", ((1..40 | ForEach-Object { "row $_" }) -join "`n") + "`n"); git add .; git commit -qm one; [IO.File]::WriteAllText("$PWD\a.txt", ((1..40 | ForEach-Object { if ($_ -in 3, 35) { "$tr $_" } else { "row $_" } }) -join "`n") + "`n") }
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [K]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][K]::SetForegroundWindow($h); Start-Sleep 2; [void][K]::Use($h, '0000041F')
  $w = [Windows.Automation.AutomationElement]::FromHandle($h)
  function Text { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl')).GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1) -replace "`r" }
  function Show { (Text) -split "`n" | Where-Object { $_.Trim() } | Select-Object -Last 26 | ForEach-Object { "     | $($_.TrimEnd())" } }
  function Send-Text([string]$s) { foreach ($c in $s.ToCharArray()) { if (-not [K]::Press($c, $false, $false)) { "     no key for $c" } } }
  function Key([int]$scan, [switch]$Ctrl, [switch]$Ext) { if ($Ext) { [K]::Far($scan) } else { [K]::Scan($scan, $false, $Ctrl, $false, $false) }; Start-Sleep -Milliseconds 250 }
  function Enter { Key 0x1C; Start-Sleep -Milliseconds 500 }
  function Until([string]$re, [int]$s = 15) { foreach ($i in 1..($s * 4)) { if ((Text) -match $re) { return $true }; Start-Sleep -Milliseconds 250 }; $false }
  function Last { @((Text).TrimEnd() -split "`n")[-1] }
  switch ($Program) {
    'tmux' {
      Send-Text 'echo before'; Enter; Send-Text 'wsl -d night'; Enter; Check 'the shell' (Until '\n\$ *$')
      Send-Text 'tmux -u new sh'; Enter; Check 'tmux starts' (Until '\[0\]'); Send-Text 'seq 1 200'; Enter; Check 'lines in it' (Until '\n200')
      [K]::Chord('b', $false, $true, $false); Send-Text '%'; Start-Sleep 1; Send-Text "echo $tr"; Enter; Check 'two panes' (Until "200 *[^\n]*") ; Check 'letters in the other' (Until "$tr"); Show
      [K]::Size($h, 700, 420); Start-Sleep 2; Check 'a smaller window' (Until '\[0\]'); Show; [K]::Size($h, 950, 620); Start-Sleep 2; Check 'and larger' (Until '\[0\]'); Show
      [K]::Chord('b', $false, $true, $false); Send-Text '['; Start-Sleep -Milliseconds 400; Send-Text 'q'; Send-Text 'exit'; Enter; Start-Sleep 1; Send-Text 'exit'; Enter; Check 'the screen before is back' (Until '(?s)before.*tmux -u new sh.*\[exited\]'); Show
      Send-Text 'exit'; Enter; Check 'and out' (Until '\n>\s*$') }
    'ssh' {
      Send-Text 'wsl -d night'; Enter; Check 'the shell' (Until '\n\$ *$')
      Send-Text 'ssh -q -p 2222 -o StrictHostKeyChecking=no root@127.0.0.1'; Enter; Start-Sleep 3; Send-Text 'echo in $SSH_TTY'; Enter; Check 'in by ssh' (Until 'in /dev/'); Send-Text 'stty size'; Enter; Check 'its size' (Until '\n24 90\n')
      [K]::Size($h, 700, 420); Start-Sleep 2; Send-Text 'stty size'; Enter; Start-Sleep 1; Check 'its size after' ((Text) -match '\n1\d [67]\d\n')
      Send-Text 'nano x.txt'; Enter; Start-Sleep 2; Send-Text "$tr nano"; Start-Sleep -Milliseconds 500; Check 'nano' (Until "$tr nano"); Show; [K]::Chord('x', $false, $true, $false); Start-Sleep -Milliseconds 500; Send-Text 'y'; Enter; Start-Sleep 1; Send-Text 'cat x.txt'; Enter; Check 'and what it wrote' (Until "cat x.txt\s*\n$tr nano")
      Send-Text 'htop'; Enter; Start-Sleep 2; Show; wsl.exe -d night -- pkill -f 'sshd.*pts'; Start-Sleep 2; Enter; Send-Text 'echo after the cut'; Enter; Check 'the connection cut inside of htop' (Until '\nafter the cut'); Show }
    'flood' {
      Send-Text 'wsl -d night'; Enter; Check 'the shell' (Until '\n\$ *$')
      Send-Text 'seq 1 300000; echo done'; $c = [Diagnostics.Stopwatch]::StartNew(); Enter; Check 'all of it' (Until '300000\ndone' 40); "     $($c.ElapsedMilliseconds) ms, with half a second of the script's own"
      Send-Text 'yes flood'; Enter; Start-Sleep 3; $c.Restart(); [K]::Chord('c', $false, $true, $false); Check 'Ctrl+C into a flood' (Until '\^C\s*\n\$ *$' 10); "     $($c.ElapsedMilliseconds) ms"
      Send-Text 'yes flood'; Enter; Start-Sleep 1; [K]::Size($h, 700, 420); Start-Sleep -Milliseconds 500; [K]::Size($h, 950, 620); Start-Sleep 1; [K]::Chord('c', $false, $true, $false); Send-Text 'clear'; Enter; Send-Text 'echo clean'; Enter; Check 'sized in a flood, then clear' (Until '^[^z]*clean\nclean\n'.Replace('^[^z]*clean', 'echo clean')); $t = @((Text) -split "`n").Count; "     $t lines are left"
      Send-Text "head -c 1000000 /dev/zero | tr '\0' x; echo; echo long"; Enter; Check 'a line of a million' (Until 'x\nlong' 20); [K]::Size($h, 700, 420); $c.Restart(); Start-Sleep -Milliseconds 300; Send-Text 'echo quick'; Enter; Check 'and it wraps anew' (Until '\nquick' 20); "     $($c.ElapsedMilliseconds) ms"; Check 'and is whole' (((Text) -replace "`n") -match 'x{1000000}long') }
  }
  Check 'no crash' (-not $p.HasExited -and -not (Test-Path "$at\iytty\crash.txt"))
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if ($bad) { throw "$bad failed" }
