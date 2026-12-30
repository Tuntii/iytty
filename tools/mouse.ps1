# With the menu or a question open, does a press beside it only take it away, on the title bar and
# its buttons too? Do the edges, the title bar and its buttons else do what they are for?
# It takes the mouse: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
$libs = 'UIAutomationClient', 'UIAutomationTypes', 'WindowsBase'; Add-Type -AssemblyName $libs
Add-Type @'
using System; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading;
public static class Mouse {
  [StructLayout(LayoutKind.Explicit, Size=40)] struct Input { [FieldOffset(8)] public int x; [FieldOffset(12)] public int y; [FieldOffset(20)] public uint flags; }
  public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll", SetLastError=true)] static extern uint SendInput(uint n, Input[] all, int size);
  [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int how);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int t, uint f);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeoutW(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint ms, out IntPtr r);
  static void Send(uint flags, int x, int y) { var i = new Input(); i.flags = flags; i.x = x; i.y = y; if (SendInput(1, new[] { i }, 40) != 1) throw new Exception("SendInput: error " + Marshal.GetLastWin32Error()); Thread.Sleep(30); }
  // Of the main display, in 65536ths.
  public static void To(int x, int y) { int w = GetSystemMetrics(0), h = GetSystemMetrics(1); Send(0x8001, (x * 65536 + w - 1) / w, (y * 65536 + h - 1) / h); }
  public static void Click(int x, int y, int times) { To(x, y); To(x, y); while (times-- > 0) { Send(2, 0, 0); Send(4, 0, 0); } }
  public static void Drag(int x, int y, int dx, int dy) { Drag(x, y, dx, dy, 100); }
  // It rests there for so many ms before it lets go.
  public static void Drag(int x, int y, int dx, int dy, int ms) { To(x, y); To(x, y); Send(2, 0, 0); for (int i = 1; i <= 8; i++) To(x + dx * i / 8, y + dy * i / 8); Thread.Sleep(ms); Send(4, 0, 0); }
  [DllImport("user32.dll")] static extern bool OpenClipboard(IntPtr h);
  [DllImport("user32.dll")] static extern bool CloseClipboard();
  [DllImport("user32.dll")] static extern IntPtr GetClipboardData(uint f);
  [DllImport("kernel32.dll")] static extern IntPtr GlobalLock(IntPtr m);
  [DllImport("kernel32.dll")] static extern bool GlobalUnlock(IntPtr m);
  // What is selected: a right click copies it. .NET's own way to the clipboard fails here.
  public static string Copy(IntPtr h) {
    IntPtr at = (IntPtr)(150 << 16 | 150); PostMessageW(h, 0x204, (IntPtr)2, at); PostMessageW(h, 0x205, IntPtr.Zero, at); Thread.Sleep(500);
    while (!OpenClipboard(IntPtr.Zero)) Thread.Sleep(1);
    IntPtr m = GetClipboardData(13); string s = "";
    if (m != IntPtr.Zero) { s = Marshal.PtrToStringUni(GlobalLock(m)); GlobalUnlock(m); }
    CloseClipboard(); return s;
  }
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  public static R Rect(IntPtr h) { R r; GetWindowRect(h, out r); return r; }
  public static string Is(IntPtr h) { return IsIconic(h) ? "minimized" : IsZoomed(h) ? "maximized" : "as it was"; }
  // How long the window takes to answer, in ms.
  public static long Answers(IntPtr h) { IntPtr r; var t = Stopwatch.StartNew(); SendMessageTimeoutW(h, 0, IntPtr.Zero, IntPtr.Zero, 0, 90000, out r); return t.ElapsedMilliseconds; }
}
'@
[void][Mouse]::SetProcessDPIAware(); $script:bad = 0
function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $what" } else { $script:bad++; "FAIL $what`n  got:  $got`n  want: $want" } }
$at = "$env:TEMP\iytty_mouse"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"window-columns = 70`nwindow-rows = 16`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
# A folder of a computer that is not there, before all others.
$path = $env:PATH; $env:PATH = "\\192.0.2.1\share;$path"
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -PassThru; $env:PATH = $path
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  $h = $p.MainWindowHandle; [void][Mouse]::SetForegroundWindow($h); [void][Mouse]::SetWindowPos($h, [IntPtr]::Zero, 100, 100, 0, 0, 5); Start-Sleep 2
  $w = [Windows.Automation.AutomationElement]::FromHandle($h)
  function Named([string]$name) { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $name)) }
  function Middle([string]$name) { $r = (Named $name).Current.BoundingRectangle; , @([int]($r.X + $r.Width / 2), [int]($r.Y + $r.Height / 2)) }
  function Place { $r = [Mouse]::Rect($h); "$($r.L),$($r.T) $($r.Ri - $r.L)x$($r.B - $r.T)" }
  # What is over the text, where the window is, and whether it fills the display. Later than a double click would be.
  function Now { Start-Sleep -Milliseconds 700; $open = 'Profiles', 'Close the window?' | Where-Object { Named $_ }; "$(if ($p.HasExited) { 'gone' } else { "$open, $(Place), $([Mouse]::Is($h))" })" }
  $menu = Middle 'Open profile menu'; $r = [Mouse]::Rect($h); $text = @(($r.L + 30), ($r.B - 40))
  $was = Place; $shut = ", $was, as it was"
  [Mouse]::Click($menu[0], $menu[1], 1); Start-Sleep -Milliseconds 50; $ms = [Mouse]::Answers($h)
  Check "the menu opens at once with a dead share in PATH ($ms ms)" ($ms -lt 1000) $true
  Check 'and is open' (Now) "Profiles$shut"
  [Mouse]::Click($text[0], $text[1], 1); Check 'a press on the text closes it' (Now) $shut
  # A selection goes on while the mouse rests past the edge of the text, here on the title bar.
  # It is a line at least each 60 ms; the moves alone would come to 24 with the 16 rows of the window.
  [Mouse]::Type($h, "for /L %i in (1,1,200) do @echo %i`r"); Start-Sleep 1
  [Mouse]::Drag($text[0], ($r.B - 120), 0, ($r.T + 15 - $r.B + 120), 3000); $n = @([Mouse]::Copy($h) -split "`n").Count
  Check "a selection dragged past the edge goes on ($n lines)" ($n -gt 40) $true
  [Mouse]::Type($h, "C:\Windows\System32\ping.exe -n 600 127.0.0.1`r"); Start-Sleep 1
  # The menu's button is beside the tab's name, which is another one now.
  $menu = Middle 'Open profile menu'; $exit = Middle 'Close'; $least = Middle 'Minimize'; $most = Middle 'Maximize'; $bar = @([int](($menu[0] + $least[0]) / 2), $least[1])
  foreach ($box in @{ name = 'Profiles'; by = $menu }, @{ name = 'Close the window?'; by = $exit }) {
    $open = "$($box.name)$shut"
    foreach ($on in @{ name = 'the title bar'; at = $bar }, @{ name = 'Minimize'; at = $least }, @{ name = 'Maximize'; at = $most }, @{ name = 'Close'; at = $exit }, @{ name = 'what opens the menu'; at = $menu }, @{ name = 'the text'; at = $text }) {
      [Mouse]::Click($box.by[0], $box.by[1], 1); $s = Now; if ($s -ne $open) { Check "$($box.name) opens" $s $open }
      [Mouse]::Click($on.at[0], $on.at[1], 1); Check "$($box.name): a press on $($on.name)" (Now) $shut
    }
    [Mouse]::Click($box.by[0], $box.by[1], 1); Start-Sleep -Milliseconds 700
    [Mouse]::Click($bar[0], $bar[1], 2); Check "$($box.name): a double click on the title bar" (Now) $shut
    [Mouse]::Click($box.by[0], $box.by[1], 1); Start-Sleep -Milliseconds 700
    [Mouse]::Drag($bar[0], $bar[1], 60, 40); Check "$($box.name): the title bar dragged" (Now) $shut
    [Mouse]::Click($box.by[0], $box.by[1], 1); Start-Sleep -Milliseconds 700
    $r = [Mouse]::Rect($h); $wide = $r.Ri - $r.L; $high = $r.B - $r.T
    [Mouse]::Drag(($r.Ri - 2), ($r.B - 60), 40, 0); Check "$($box.name): the right edge" (Now) "$($box.name), $($r.L),$($r.T) $($wide + 40)x$high, as it was"
    [Mouse]::Drag(($r.Ri + 38), ($r.B - 60), -40, 0); Check "$($box.name): and back" (Now) $open
    [Mouse]::Drag($bar[0], ($r.T + 2), 0, -30); Check "$($box.name): the upper edge" (Now) "$($box.name), $($r.L),$($r.T - 30) ${wide}x$($high + 30), as it was"
    [Mouse]::Drag($bar[0], ($r.T - 28), 0, 30); Check "$($box.name): and back" (Now) $open
    [Mouse]::Click($bar[0], $bar[1], 1); Check "$($box.name): closed" (Now) $shut
    # Windows' own menus go when another window comes to the front; a question waits.
    [Mouse]::Click($box.by[0], $box.by[1], 1); $s = Now; if ($s -ne $open) { Check "$($box.name) opens once more" $s $open }
    [Mouse]::Click(30, 30, 1); $then = if ($box.name -eq 'Profiles') { $shut } else { $open }
    Check "$($box.name): a press on another window" "$(Now), $([Mouse]::GetForegroundWindow() -eq $h)" "$then, False"
    [void][Mouse]::SetForegroundWindow($h); Check "$($box.name): back in front" "$(Now), $([Mouse]::GetForegroundWindow() -eq $h)" "$then, True"
    if ($then -eq $open) { [Mouse]::Click($bar[0], $bar[1], 1); Check "$($box.name): and closed" (Now) $shut }
  }
  # Without a box.
  $r = [Mouse]::Rect($h); [Mouse]::Drag($bar[0], $bar[1], 60, 40); Check 'the title bar moves the window' (Now) ", $($r.L + 60),$($r.T + 40) $($r.Ri - $r.L)x$($r.B - $r.T), as it was"
  [Mouse]::Drag(($bar[0] + 60), ($bar[1] + 40), -60, -40); Check 'and back' (Now) $shut
  [Mouse]::Click($bar[0], $bar[1], 2); Check 'a double click fills the display' ((Now) -replace '.*, ') 'maximized'
  $there = Middle 'Restore'; [Mouse]::Click($there[0], $there[1], 1); Check 'Restore' (Now) $shut
  [Mouse]::Click($most[0], $most[1], 1); Check 'Maximize' ((Now) -replace '.*, ') 'maximized'
  $there = Middle 'Minimize'; [Mouse]::Click($bar[0], $there[1], 2); Check 'a double click brings it back' (Now) $shut
  [Mouse]::Click($least[0], $least[1], 1); Check 'Minimize' ((Now) -replace '.*, ') 'minimized'
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
# On a first start there is no folder for the settings: a file written there is heeded at once too.
Add-Type -AssemblyName System.Drawing
$env:APPDATA = "$env:TEMP\iytty_first_$(Get-Random)"; New-Item -ItemType Directory $env:APPDATA | Out-Null
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -PassThru
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  [void][Mouse]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep 2
  New-Item -ItemType Directory -Force "$env:APPDATA\iytty" | Out-Null
  "background = #800000`nupdates = off" | Out-File -Encoding ascii "$env:APPDATA\iytty\settings.txt"; Start-Sleep 2
  $r = [Mouse]::Rect($p.MainWindowHandle); $i = New-Object Drawing.Bitmap 1, 1
  [Drawing.Graphics]::FromImage($i).CopyFromScreen([int](($r.L + $r.Ri) / 2), [int](($r.T + $r.B) / 2), 0, 0, $i.Size); $c = $i.GetPixel(0, 0)
  Check 'on a first start a new file of settings is heeded' "$($c.R) $($c.G) $($c.B)" '128 0 0'
} finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
"$script:bad failed"; exit $script:bad
