# Copies and pastes while another program has the clipboard open: for less time than iytty waits
# for it, and for more, which it has to say. Then several lines, into programs of each kind.
# It takes the keyboard and the clipboard: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase, System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading;
public static class Clip {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeoutW(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint ms, out IntPtr r);
  [DllImport("user32.dll")] static extern bool OpenClipboard(IntPtr h);
  [DllImport("user32.dll")] static extern bool CloseClipboard();
  [DllImport("user32.dll")] static extern IntPtr GetClipboardData(uint f);
  [DllImport("kernel32.dll")] static extern IntPtr GlobalLock(IntPtr m);
  [DllImport("kernel32.dll")] static extern bool GlobalUnlock(IntPtr m);
  [DllImport("user32.dll")] static extern bool EmptyClipboard();
  [DllImport("user32.dll")] static extern IntPtr SetClipboardData(uint f, IntPtr m);
  [DllImport("kernel32.dll")] static extern IntPtr GlobalAlloc(uint f, UIntPtr n);
  // A text of so many bytes.
  public static void Bytes(int n) {
    IntPtr m = GlobalAlloc(2, (UIntPtr)(uint)n), p = GlobalLock(m); for (int i = 0; i < n; i++) Marshal.WriteByte(p, i, 0x41); GlobalUnlock(m);
    while (!OpenClipboard(IntPtr.Zero)) Thread.Sleep(1);
    EmptyClipboard(); SetClipboardData(13, m); CloseClipboard();
  }
  // .NET's own GetText sometimes says that there is none though there is.
  public static string Text() {
    while (!OpenClipboard(IntPtr.Zero)) Thread.Sleep(1);
    IntPtr m = GetClipboardData(13); string s = "";
    if (m != IntPtr.Zero) { s = Marshal.PtrToStringUni(GlobalLock(m)); GlobalUnlock(m); }
    CloseClipboard(); return s;
  }
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  public static void RightClick(IntPtr h) { IntPtr at = (IntPtr)(150 << 16 | 150); PostMessageW(h, 0x204, (IntPtr)2, at); PostMessageW(h, 0x205, IntPtr.Zero, at); Thread.Sleep(500); }
  // Holds them for so long that the last one is pressed again and again.
  public static void Hold(params int[] keys) { foreach (int k in keys) keybd_event((byte)k, 0, 0, UIntPtr.Zero); int last = keys[keys.Length - 1]; for (int i = 0; i < 20; i++) { Thread.Sleep(40); keybd_event((byte)last, 0, 0, UIntPtr.Zero); } Array.Reverse(keys); foreach (int k in keys) keybd_event((byte)k, 0, 2, UIntPtr.Zero); Thread.Sleep(500); }
  // Presses the keys while this program has the clipboard open, for so long after the last of
  // them. The longest that the window gave no answer, in ms.
  public static int Press(IntPtr h, int ms, params int[] keys) {
    double most = 0; bool stop = false;
    var asks = new Thread(() => { while (!stop) { IntPtr r; var t = Stopwatch.StartNew(); SendMessageTimeoutW(h, 0, IntPtr.Zero, IntPtr.Zero, 0, 20000, out r); most = Math.Max(most, t.Elapsed.TotalMilliseconds); Thread.Sleep(0); } });
    int last = keys.Length - 1;
    for (int i = 0; i < last; i++) { keybd_event((byte)keys[i], 0, 0, UIntPtr.Zero); Thread.Sleep(20); }
    asks.Start(); Thread.Sleep(200);
    if (ms > 0) while (!OpenClipboard(IntPtr.Zero)) Thread.Sleep(1);
    keybd_event((byte)keys[last], 0, 0, UIntPtr.Zero); Thread.Sleep(ms);
    if (ms > 0) CloseClipboard();
    Array.Reverse(keys); foreach (int k in keys) keybd_event((byte)k, 0, 2, UIntPtr.Zero);
    Thread.Sleep(500); stop = true; asks.Join(); return (int)most;
  }
}
'@
$bad = 0
function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $what" } else { $script:bad++; "FAIL $what`n  got:  $got`n  want: $want" } }
[void][Clip]::SetProcessDPIAware()
$at = "$env:TEMP\iytty_clipboard"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"window-columns = 60`nwindow-rows = 12`ncursor-blink = off`nconfirm-close = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
# What a program sends to have a text copied, once Enter is pressed.
'[void][Console]::ReadLine(); [Console]::Write([char]27 + "]52;c;ZnJvbSBhIHByb2dyYW0=" + [char]27 + "\")' | Out-File -Encoding ascii "$at\osc.ps1"
$copy = 0x11, 0x10, 0x43; $paste = 0x11, 0x10, 0x56; $enter = , 0x0D
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k "prompt $g$s& cls"' -WorkingDirectory $at -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  $h = $p.MainWindowHandle; [void][Clip]::SetForegroundWindow($h); Start-Sleep 3
  $one = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl'
  $text = [Windows.Automation.AutomationElement]::FromHandle($h).FindFirst('Children', $one)
  $t = $text.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
  function Wipe { [Clip]::Type($h, "cls`r"); Start-Sleep -Milliseconds 500 }
  function Has([string]$s) { [Windows.Forms.Clipboard]::SetText($s) }
  function Copied { [Clip]::Text().Trim() }
  # A note is light on the last row, which is dark without one.
  function Noted {
    $b = $text.Current.BoundingRectangle; $i = New-Object Drawing.Bitmap 1, 1
    [Drawing.Graphics]::FromImage($i).CopyFromScreen([int]$b.Right - 30, [int]$b.Bottom - 20, 0, 0, $i.Size); $i.GetPixel(0, 0).R -gt 128
  }
  foreach ($ms in 0, 50, 2000) {
    $long = $ms -gt 1000; $most = @()
    Wipe; Has 'old'; $t.DocumentRange.Select(); Start-Sleep -Milliseconds 300
    $most += [Clip]::Press($h, $ms, $copy); Check "held for $ms ms: a copy, and whether it says that it failed" "$(Copied), $(Noted)" $(if ($long) { 'old, True' } else { '>, False' })
    if ($long) { [Clip]::RightClick($h); Check 'it is still selected, for a second try with the mouse' "$(Copied), $(Noted)" '>, False' }
    Has 'old'; [Clip]::Type($h, "powershell -NoProfile -ExecutionPolicy Bypass -File osc.ps1`r"); Start-Sleep 3
    $most += [Clip]::Press($h, $ms, $enter); Check "held for $ms ms: a program's copy" "$(Copied), $(Noted)" $(if ($long) { 'old, True' } else { 'from a program, False' })
    Start-Sleep 1; Wipe; Has 'pasted'
    $most += [Clip]::Press($h, $ms, $paste); Check "held for $ms ms: a paste" "$($t.DocumentRange.GetText(-1).Trim()), $(Noted)" $(if ($long) { '>, True' } else { '> pasted, False' })
    [Clip]::Type($h, "`r"); "     the window gave no answer for $($most -join ', ') ms"
    Check 'never for long' (($most | Measure-Object -Maximum).Maximum -lt 1000) $true
  }
  # Ctrl+C copies what is selected, and is the program's if nothing is.
  $end = 0x11, 0x43
  function Last { @($t.DocumentRange.GetText(-1).TrimEnd() -split "`n")[-1].Trim() }
  function Runs { [bool](Get-CimInstance Win32_Process -Filter "Name='PING.EXE' AND CommandLine LIKE '%127.0.0.3%'") }
  Wipe; [Clip]::Type($h, "ping -n 60 127.0.0.3`r"); Start-Sleep 2
  Has 'old'; $t.DocumentRange.Select(); Start-Sleep -Milliseconds 300; [void][Clip]::Press($h, 0, $end)
  Check 'Ctrl+C copies what is selected, and the program runs on' "$((Copied) -match '127\.0\.0\.3'), $(Runs)" 'True, True'
  Has 'old'; $t.DocumentRange.Select(); Start-Sleep -Milliseconds 300; [Clip]::Hold($end)
  Check 'held down it only copies' "$((Copied) -match '127\.0\.0\.3'), $(Runs)" 'True, True'
  Has 'old'; [void][Clip]::Press($h, 0, $end); Start-Sleep 1
  Check 'the next one ends the program' "$(Copied), $(Runs), $(Last)" 'old, False, >'
  Wipe; [Clip]::Type($h, 'abc'); $t.DocumentRange.Select(); Start-Sleep -Milliseconds 300; [Clip]::Type($h, 'd'); [void][Clip]::Press($h, 0, $end); Start-Sleep 1
  Check 'after typing nothing is selected' "$(Copied), $(Last)" 'old, >'
  # A paste is never longer than what was copied.
  $sizes = 0..24 | ForEach-Object { 9 + 2 * $_ }
  $wrong = @(foreach ($n in $sizes) {
    Wipe; [Clip]::Bytes($n); [void][Clip]::Press($h, 0, $paste); $got = $t.DocumentRange.GetText(-1).Trim().Length - 2
    [void][Clip]::Press($h, 0, 0x1B); if ($got -lt 1 -or $got -gt [math]::Floor($n / 2)) { "$n bytes: $got" } })
  Check "texts of $($sizes.Count) sizes are pasted as long as they are" ($wrong -join ', ') ''
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
# Two lines are asked about where each would run. Where a program can tell a paste from typing they
# come as one, and in vim without the indents of typed ones.
$bash = '"C:\Program Files\Git\bin\bash.exe" -l'
foreach ($o in @{ is = 'cmd'; line = 'cmd.exe /k "prompt $g$s"' }, @{ is = 'Windows PowerShell'; line = 'powershell.exe -NoLogo' }, @{ is = 'PowerShell 7'; line = 'pwsh.exe -NoLogo' }, @{ is = 'Git Bash'; line = "$bash -i" }, @{ is = 'vim'; line = "$bash -c `"vim --clean -n -c 'set ai' -c startinsert`"" }) {
  $asks = $o.is -match 'cmd|Shell'; $in = $o.is
  $p = Start-Process $Exe -ArgumentList $o.line -WorkingDirectory $at -PassThru; $held = $p.Handle
  try {
    foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
    $h = $p.MainWindowHandle; [void][Clip]::SetForegroundWindow($h); Start-Sleep 9
    $w = [Windows.Automation.AutomationElement]::FromHandle($h)
    $t = $w.FindFirst('Children', $one).GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
    function Rows { @($t.DocumentRange.GetText(-1) -split "`n" | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ }) }
    # The question if there is one, and which of the lines have run.
    function State { Start-Sleep 2; $n = $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), 'Paste 2 lines?')); "$(if ($n) { 'asks' }), $((Rows | Where-Object { $_ -cin 'a1', 'b2', 'c3' }) -join ' ')" }
    if ($in -eq 'vim') {
      Has "  a1`r`n  b2"; [void][Clip]::Press($h, 0, $paste); Check "${in}: two lines" (State) ', '
      Check "${in}: as they are" ((Rows)[0..1] -join '|') '  a1|  b2'
      continue
    }
    Has "echo a1`r`necho b2`r`n"; [void][Clip]::Press($h, 0, $paste); Check "${in}: two lines" (State) $(if ($asks) { 'asks, ' } else { ', ' })
    if ($asks) {
      [void][Clip]::Press($h, 0, 0x1B); Check "${in}: Esc" (State) ', '
      [void][Clip]::Press($h, 0, $paste); [void][Clip]::Press($h, 0, $enter); Check "${in}: Enter" (State) ', a1 b2'
    } else { [void][Clip]::Press($h, 0, $enter); Check "${in}: Enter runs them" (State) ', a1 b2' }
    # One line waits for Enter, though it was copied with its end.
    Has "echo c3`r`n"; [void][Clip]::Press($h, 0, $paste); Check "${in}: one line" (State) ', a1 b2'
    [void][Clip]::Press($h, 0, $enter); Check "${in}: and Enter" (State) ', a1 b2 c3'
  } finally {
    # As a user does it: Git Bash's programs outlive an iytty that is only stopped.
    if (-not $p.HasExited) { [void]$p.CloseMainWindow(); if (-not $p.WaitForExit(10000)) { Stop-Process -Id $p.Id -Force; $bad++; "FAIL ${in}: it does not close" } }
  }
}
if ($bad) { throw "$bad failed" }
