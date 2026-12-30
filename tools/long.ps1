# Hard use for a long time: eight tabs, two of them with two panes, nine programs that do not stop
# writing, another size all the time, tabs opened and closed, text looked for, the settings and the
# menu of shells opened, the screen read as a screen reader does. Every few minutes a row says what
# iytty holds and how long a key takes to its letter while all of that goes on.
# GitHub's machines do this for an hour each week (ci.yml). It takes the keyboard: not for a PC that
# somebody works at.
param([string]$Exe = "$PWD\iytty.exe", [double]$Minutes = 60, [string]$Only = 'output size tabs find page menu')
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading;
public static class Desk {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
  [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr d);
  [DllImport("gdi32.dll")] static extern uint GetPixel(IntPtr d, int x, int y);
  [DllImport("user32.dll")] public static extern uint GetGuiResources(IntPtr p, uint kind);
  const uint Cursor = 0xFF00FF;
  public static IntPtr Find(int pid) { var h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) break; } return h; }
  public static void Press(params byte[] keys) { foreach (var k in keys) { keybd_event(k, 0, 0, UIntPtr.Zero); Thread.Sleep(15); } Array.Reverse(keys); foreach (var k in keys) { keybd_event(k, 0, 2, UIntPtr.Zero); Thread.Sleep(15); } }
  public static void Type(IntPtr h, string s) { foreach (var c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  static void Key(IntPtr h, int k, int scan) { PostMessageW(h, 0x100, (IntPtr)k, (IntPtr)(scan << 16 | 1)); PostMessageW(h, 0x101, (IntPtr)k, (IntPtr)unchecked((int)(0xC0000001u | (uint)scan << 16))); }
  // How long each of n keys takes until the cursor is behind its letter, in ms.
  public static List<double> Keys(IntPtr h, int n) {
    var all = new List<double>(); var d = GetDC(h);
    try {
      while (all.Count < n) {
        Key(h, 0x1B, 1); Thread.Sleep(400);
        int x = -1, y = 0, w = 0;
        for (y = 60; y < 700 && x < 0; y += 8) for (int i = 4; i < 200; i += 4) if (GetPixel(d, i, y) == Cursor) { x = i; break; }
        if (x < 0) throw new Exception("there is no cursor");
        y -= 8; while (GetPixel(d, x - 1, y) == Cursor) x--; while (GetPixel(d, x + w, y) == Cursor) w++;
        for (int i = 1; i <= 20 && all.Count < n; i++) {
          var s = Stopwatch.StartNew(); Key(h, 0x41, 0x1E);
          while (GetPixel(d, x + i * w + w / 2, y) != Cursor) if (s.ElapsedMilliseconds > 5000) throw new Exception("no letter after 5 s");
          all.Add(s.Elapsed.TotalMilliseconds); Thread.Sleep(20);
        }
      }
      Key(h, 0x1B, 1);
    } finally { ReleaseDC(h, d); }
    all.Sort(); return all;
  }
}
'@
$ctrl = 0x11; $shift = 0x10; $alt = 0x12; $tab = 0x09
$at = New-Item -ItemType Directory -Force "$env:TEMP\iytty-long\iytty" | ForEach-Object { $_.Parent.FullName }
Remove-Item "$at\stop", "$at\iytty\crash.txt" -ErrorAction SilentlyContinue
"shell = cmd.exe /k prompt `$g`ncursor-color = #ff00ff`ncursor-blink = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$e = [char]27
$lines = foreach ($i in 1..2000) { "$i $e[3$($i % 8)mçay ocağı 漢字 🎉 https://example.com/$i$e[0m $('a longer line now and then ' * ($i % 7))" }
# What programs send besides: text that blinks, joined emoji, margins, the other screen, links,
# colours, titles, progress, notifications, something to copy.
$more = "$e[5mblinks$e[25m 👨‍👩‍👧‍👦 👍🏽 🇹🇷 ❤️", "$e[?69h$e[10;60s$e[5;15r$e[15;10H`n`n`n$e[?69l$e[r$e[999;1H", "$e[?1049h$e[5mthere$e[?1049l", "$e]8;;https://example.com/a$e\a link$e]8;;$e\",
  "$e[?5h$e[?5l$e]4;1;#ff0000$e\$e]104;1$e\", "$e]2;a title$e\$e]22;pointer$e\$e]22;$e\", "$e]9;4;1;40$e\$e]9;4;0$e\", "$e]9;something is done$e\", "$e]52;c;aGk=$e\"
foreach ($i in 0..199) { $lines[10 * $i] += $more[$i % $more.Count] }
[IO.File]::WriteAllLines("$at\text.txt", $lines, (New-Object Text.UTF8Encoding $false))
# One writes as fast as it can, the others each second.
"@chcp 65001 >nul`r`n:again`r`n@type `"$at\text.txt`"`r`n@if not `"%1`"==`"on`" ping -n 2 127.0.0.1 >nul`r`n@if not exist `"$at\stop`" goto again`r`n@cls" | Out-File -Encoding ascii "$at\load.cmd"
$env:APPDATA = $at
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -PassThru
foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Desk]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
function Size([int]$w, [int]$hh) { [void][Desk]::SetWindowPos($h, [IntPtr]::Zero, 40, 40, $w, $hh, 0x14) }
function First { [void][Desk]::SetForegroundWindow($h); [Desk]::Press($ctrl, $alt, 0x31); Start-Sleep -Milliseconds 300 }
function Load([string]$how) { if ($Only -match 'output') { [Desk]::Type($h, "$at\load.cmd $how`r") } }
Size 1100 700; [void][Desk]::SetForegroundWindow($h); Start-Sleep 2
# The shell that is typed into has a busy one next to it.
[Desk]::Press($alt, $shift, 0xBB); Start-Sleep 1; Load; [Desk]::Press($alt, 0x25)
foreach ($t in 2..8) {
  [Desk]::Press($ctrl, $shift, 0x54); Start-Sleep 1; Load $(if ($t -eq 8) { 'on' })
  if ($t -eq 5) { [Desk]::Press($alt, $shift, 0xBD); Start-Sleep 1; Load }
}
$rows = New-Object Collections.Generic.List[object]
function Row([string]$when) {
  First; Size 1100 700; Start-Sleep 1
  $k = [Desk]::Keys($h, 100); $p.Refresh()
  $r = [pscustomobject]@{ When = $when; Own = $p.PrivateMemorySize64 / 1MB; Ram = $p.WorkingSet64 / 1MB; Handles = $p.HandleCount; Gdi = [Desk]::GetGuiResources($p.Handle, 0); Middle = $k[50]; Most = $k[95]; Cpu = $p.TotalProcessorTime.TotalSeconds; Rounds = $script:round }
  $rows.Add($r); Write-Host ('{0,-9} {1,6:0.0} MB, {2,6:0.0} in RAM, {3} handles, {4} GDI, key {5:0.00} / {6:0.00} ms, CPU {7:0} s, round {8}' -f $when, $r.Own, $r.Ram, $r.Handles, $r.Gdi, $r.Middle, $r.Most, $r.Cpu, $r.Rounds)
}
# Opens the menu, reads its rows and the text, and closes it. A program of its own, as Windows keeps
# what it told this kind of client until that ends.
$menu = @'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$w = [Windows.Automation.AutomationElement]::FromHandle([IntPtr]HANDLE)
function One($what, $is) { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::$what), $is)) }
$button = (One NameProperty 'Open profile menu').GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern)
$button.Invoke(); Start-Sleep -Milliseconds 200
$rows = (One NameProperty 'Profiles').FindAll('Children', [Windows.Automation.Condition]::TrueCondition).Count
$button.Invoke(); Start-Sleep -Milliseconds 200
$text = (One ClassNameProperty 'TermControl').GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(2000)
if ($rows -and $text) { 'read' }
'@.Replace('HANDLE', $h)
$menu = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($menu))
$round = 0; $menus = 0; $clock = [Diagnostics.Stopwatch]::StartNew(); $step = [Math]::Max($Minutes / 12, 1); $next = $step
Start-Sleep 5; Row 'at first'
while ($clock.Elapsed.TotalMinutes -lt $Minutes) {
  $round++
  if ($Only -match 'size') { foreach ($i in 1..5) { Size (600 + 130 * (($round + $i) % 6)) (350 + 90 * (($round + 2 * $i) % 5)); Start-Sleep -Milliseconds 200 } }
  if ($Only -match 'tabs') {
    [Desk]::Press($ctrl, $shift, 0x54); Start-Sleep -Milliseconds 700; [Desk]::Press($ctrl, $shift, 0x57); Start-Sleep -Milliseconds 300
    foreach ($i in 1..8) { [Desk]::Press($ctrl, $tab); Start-Sleep -Milliseconds 100 }
  }
  if ($Only -match 'find') {
    [Desk]::Press($ctrl, $alt, (0x31 + $round % 8)); [Desk]::Press($ctrl, $shift, 0x46); Start-Sleep -Milliseconds 200
    [Desk]::Type($h, 'longer'); Start-Sleep -Milliseconds 300; [Desk]::Press(0x0D); [Desk]::Press(0x0D); [Desk]::Press(0x1B)
  }
  if ($Only -match 'page') { [Desk]::Press($ctrl, 0xBC); Start-Sleep -Milliseconds 300; foreach ($i in 1..4) { [Desk]::Press(0x28); Start-Sleep -Milliseconds 50 }; [Desk]::Press(0x1B); Start-Sleep -Milliseconds 100 }
  if ($Only -match 'menu' -and (powershell -NoProfile -EncodedCommand $menu) -eq 'read') { $menus++ }
  Start-Sleep -Milliseconds 500
  # If it went wrong, a key that was pressed here closed the box that says so.
  if ($p.HasExited) { Get-Content "$at\iytty\crash.txt" -ErrorAction SilentlyContinue; throw "iytty is gone after $([int]$clock.Elapsed.TotalMinutes) minutes: $($p.ExitCode)" }
  if ($clock.Elapsed.TotalMinutes -ge $next) { Row "$([Math]::Round($clock.Elapsed.TotalMinutes)) min"; $next += $step }
}
New-Item -ItemType File "$at\stop" -Force | Out-Null; Start-Sleep 8; Row 'all quiet'
$kids = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count
Stop-Process -Id $p.Id -Force
$table = @("Eight tabs for $Minutes minutes, $round rounds: $Only; the menu $menus times; $kids shells at the end", '', '| After | Memory of its own | In RAM | Handles | GDI | Key to letter, middle | 95% under |', '|---|---|---|---|---|---|---|') + ($rows | ForEach-Object { '| {0} | {1:0.0} MB | {2:0.0} MB | {3} | {4} | {5:0.00} ms | {6:0.00} ms |' -f $_.When, $_.Own, $_.Ram, $_.Handles, $_.Gdi, $_.Middle, $_.Most })
$table; if ($env:GITHUB_STEP_SUMMARY) { $table | Out-File -Append -Encoding utf8 $env:GITHUB_STEP_SUMMARY }

# Its own memory still grows a little in the second half: the collector keeps the most it ever
# needed of each size, and every size of the window asks for others.
$half = $rows[[int][Math]::Floor($rows.Count / 2)]; $end = $rows[-1]
$bad = @(
  if ($end.Own - $half.Own -gt 30) { 'its own memory grew' }
  if ($end.Ram - $half.Ram -gt 20) { 'its memory in RAM grew' }
  if ($end.Handles - $half.Handles -gt 20) { 'handles are left open' }
  if ($end.Gdi - $half.Gdi -gt 10) { 'GDI objects are left' }
  if ($Only -match 'menu' -and $menus -lt $round / 2) { "the menu came only $menus times in $round" }
  if ($end.Middle -gt 5) { 'keys are slow in a quiet window' }
)
if ($bad) { throw "after $Minutes minutes $($bad -join ', ')" }
