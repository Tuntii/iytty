# Not to be merged. Programs that developers open every day, with real keys: python, node, nvim, edit, git add -p.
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
  switch ($Program) {
    'python' {
      Send-Text 'python'; Enter; Check 'it starts' (Until '>>> *$')
      Send-Text "a = '$tr'"; Enter; Send-Text 'print(a, len(a))'; Enter; Check 'letters go in and out' (Until "\n$tr 3\n")
      Key 0x48 -Ext; Start-Sleep -Milliseconds 300; Check 'Up brings the line before' ((Text).TrimEnd() -match 'print\(a, len\(a\)\)$'); Enter
      Send-Text 'import time; time.sleep(60)'; Enter; Start-Sleep 1; [K]::Chord('c', $false, $true, $false); Check 'Ctrl+C stops it' (Until 'KeyboardInterrupt')
      Send-Text 'exit()'; Enter; Check 'and out' (Until '\n>\s*$'); Show }
    'node' {
      Send-Text 'node'; Enter; Check 'it starts' (Until 'Welcome to Node[^$]*\n> *$')
      Send-Text "a = '$tr'; a + a.length"; Enter; Check 'letters go in and out' (Until "'${tr}3'")
      Key 0x48 -Ext; Start-Sleep -Milliseconds 300; Check 'Up brings the line before' ((Text).TrimEnd() -match "a \+ a\.length(\n.*)?$"); Enter
      Send-Text 'while (true) {}'; Enter; Start-Sleep 1; [K]::Chord('c', $false, $true, $false); Check 'Ctrl+C stops it' (Until 'interrupted|ERR_SCRIPT')
      Send-Text '.exit'; Enter; Check 'and out' (Until '\n>\s*$'); Show }
    'nvim' {
      Send-Text 'echo before'; Enter; Send-Text 'nvim -u NONE n.txt'; Enter; Check 'it starts' (Until '~\n~'); Start-Sleep 1
      Send-Text "i$tr 1"; Enter; Send-Text 'two'; Key 1; Send-Text ':set number'; Enter; Check 'text and numbers' (Until "1 $tr 1\s*\n\s*2 two")
      Send-Text ':vsplit'; Enter; Check 'a split' (Until "$tr 1 .*1 $tr 1"); Show
      [K]::Size($h, 700, 420); Start-Sleep 2; Check 'and in a smaller window' (Until "$tr 1 .*1 $tr 1"); Show
      Send-Text ':wqa'; Enter; Check 'the screen before is back' (Until 'before[^~]*\n>\s*$'); Check 'and the file is right' ((Get-Content -Raw -Encoding UTF8 n.txt) -match "^$tr 1\r?\ntwo\r?\n$"); Show }
    'edit' {
      Send-Text 'echo before'; Enter; Send-Text 'edit e.txt'; Enter; Check 'it starts' (Until 'File'); Start-Sleep 1
      Send-Text "$tr 1"; Enter; Send-Text 'two'; Check 'text' (Until "$tr 1"); Show
      Key 0x1F -Ctrl; Start-Sleep 1; Key 0x10 -Ctrl; Check 'the screen before is back' (Until 'before[^~]*\n>\s*$'); Check 'and the file is right' ((Test-Path e.txt) -and (Get-Content -Raw -Encoding UTF8 e.txt) -match "^$tr 1\r?\ntwo"); Show }
    'git' {
      Send-Text 'git add -p'; Enter; Check 'it asks' (Until '\(1/2\) Stage this hunk'); Send-Text 'y'; Enter; Check 'and again' (Until '\(2/2\) Stage this hunk'); Show; Send-Text 'n'; Enter
      Start-Sleep 1; $got = git diff --cached --numstat; Check "one is taken: $got" ($got -match '^1\s+1\s+a.txt')
      Send-Text 'git log -p'; Enter; Start-Sleep 1; Send-Text 'q'; Start-Sleep -Milliseconds 600; Send-Text 'git -c core.pager=less diff'; Enter; Start-Sleep 1; Check 'letters in less' (Until $tr); Send-Text 'q'; Check 'and out' (Until '\n>\s*$'); Show }
  }
  Check 'no crash' (-not $p.HasExited -and -not (Test-Path "$at\iytty\crash.txt"))
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if ($bad) { throw "$bad failed" }
