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
    'cmd' {
      foreach ($c in 'echo one', 'echo two', 'echo three') { Send-Text $c; Enter }
      Key 0x48 -Ext; Key 0x48 -Ext; Check 'Up twice' ((Last) -match '> ?echo two$'); Key 0x50 -Ext; Check 'Down' ((Last) -match 'echo three$'); Key 1; Check 'Esc empties the line' ((Last) -match '^>\s*$')
      Send-Text 'echo o'; Key 0x42; Check 'F8 finds by its beginning' ((Last) -match 'echo one$'); Key 1
      Key 0x3D; Check 'F3 brings the last line' ((Last) -match 'echo (one|three)$'); Key 1
      Key 0x41; Start-Sleep -Milliseconds 500; '     F7:'; Show; Key 1; Key 1
      Send-Text 'cd \win'; Key 0x0F; Start-Sleep -Milliseconds 500; Check 'Tab completes' ((Last) -match 'cd (\\|C:\\|")*\\?Windows"?$'); Key 0x0E; Key 0x0E; Key 1
      Send-Text "set /p a=${tr}? "; Enter; Send-Text "${tr}x"; Enter; Send-Text 'echo [%a%]'; Enter; Check 'set /p' (Until "\n\[${tr}x\]")
      Send-Text 'choice /c eh /m Sure'; Enter; Check 'choice asks' (Until 'Sure \[E,H\]\?'); Send-Text 'h'; Start-Sleep -Milliseconds 500; Send-Text 'echo [%errorlevel%]'; Enter; Check 'and is answered' (Until '\n\[2\]')
      Send-Text 'pause'; Enter; Send-Text 'x'; Start-Sleep -Milliseconds 400; Send-Text 'title my title'; Enter; Check 'a title' ($w.Current.Name -match 'my title')
      Send-Text 'mode con cols=70 lines=20'; Enter; Start-Sleep 1; Send-Text 'mode con'; Enter; Check 'mode con' (Until '(?s)Lines:\s+20.*Columns:\s+70'); Show
      Send-Text 'more C:\Windows\System32\drivers\etc\services'; Enter; Check 'more waits' (Until '-- More'); Send-Text ' '; Start-Sleep -Milliseconds 400; Send-Text 'q'; Check 'and out' (Until '\n>\s*$')
      Send-Text 'cls'; Enter; Send-Text 'color 1f'; Enter; Send-Text 'echo end'; Enter; Check 'cls and color' (Until '^[^z]*> ?echo end\nend\n'); Show }
    'powershell' {
      Send-Text 'powershell -NoLogo -NoProfile'; Enter; Check 'it starts' (Until 'PS [^\n]*> *$'); Start-Sleep 1
      Send-Text '1..8 | % { Write-Progress Busy "step $_" -PercentComplete ($_*12); sleep -m 300 }; echo ready'; Enter; Check 'a bar of progress' (Until '(?s)Busy.*step \d.*\[o+' 8); Show; Check 'and it goes' (Until '\nready\n'); Start-Sleep -Milliseconds 500; Check 'without a trace' ((Text) -notmatch '\[o+'); Show
      Send-Text '$s = Read-Host Word -AsSecureString; $s.Length'; Enter; Send-Text 'abc'; Start-Sleep -Milliseconds 300; Check 'a password shows stars' (Until 'Word: \*\*\*\s*$'); Enter; Check 'and is three long' (Until '\n3\n')
      Send-Text 'Remove-Item C:\nothing -Confirm; New-Item x.txt -Confirm'; Enter; Check 'a question' (Until 'Are you sure'); Send-Text 'n'; Enter; Start-Sleep -Milliseconds 500; Check 'no is no' (-not (Test-Path x.txt))
      Send-Text 'cls'; Enter; Send-Text '$Host.UI.RawUI.WindowSize.ToString() + $Host.UI.RawUI.CursorPosition'; Enter; Check 'the size' (Until '\n90,24\d+,\d+'); Show
      Send-Text '$r = $Host.UI.RawUI.GetBufferContents((New-Object Management.Automation.Host.Rectangle 0,0,1,0)); [string]$r[0,0].Character + $r[0,1].Character'; Enter; Check 'the screen read back' (Until '\nPS\n')
      Send-Text 'Get-Proc'; Key 0x0F; Start-Sleep -Milliseconds 800; Check 'Tab completes' ((Last) -match 'Get-Process$'); [K]::Chord('c', $false, $true, $false); Start-Sleep -Milliseconds 500
      [K]::Chord('r', $false, $true, $false); Start-Sleep -Milliseconds 400; Send-Text 'RawUI'; Start-Sleep -Milliseconds 500; Check 'Ctrl+R looks back' (Until 'bck-i-search: RawUI'); Show; Key 1; Send-Text 'exit'; Enter; Check 'and out' (Until '\n>\s*$') }
    'far' {
      curl.exe -fsSL --retry 5 -o f.7z https://github.com/FarGroup/FarManager/releases/download/ci/v3.0.6773.5107/Far_3.0.6773.5107_x64_20261230_323af61.7z; 7z x -y -ofar f.7z | Out-Null; 'aaa', 'bbb' | ForEach-Object { New-Item "$_$tr.txt" -Value "one$_" | Out-Null }
      Send-Text 'echo before'; Enter; Send-Text 'far\far.exe -s . .'.Replace(' -s . .', ''); Enter; Check 'it starts' (Until '1\S* *(Help|Left)' 20); Start-Sleep 2; Show
      Send-Text "echo $tr"; Start-Sleep -Milliseconds 400; Check 'its command line' (Until "echo $tr"); Enter; Start-Sleep 1; Check 'a command runs' (Until 'Help'); [K]::Chord('o', $false, $true, $false); Start-Sleep 1; Show; [K]::Chord('o', $false, $true, $false); Start-Sleep 1
      [K]::Size($h, 700, 420); Start-Sleep 2; Show; Check 'a smaller window' (Until 'Help'); [K]::Size($h, 950, 620); Start-Sleep 2; Show
      Key 0x44; Start-Sleep 1; Enter; Check 'and out' (Until '\n>\s*$'); Show }
  }
  Check 'no crash' (-not $p.HasExited -and -not (Test-Path "$at\iytty\crash.txt"))
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if ($bad) { throw "$bad failed" }
