# Temporary: uses the terminal as a person does, and shows what is on it after each step.
param([string]$Exe, [string]$Term = 'iytty', [string[]]$Parts, [string]$Wt)
$ErrorActionPreference = 'Stop'; $OutputEncoding = [Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
$Parts = $Parts -split '_'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase, System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class D {
  [StructLayout(LayoutKind.Explicit, Size=40)] struct I { [FieldOffset(0)] public int type; [FieldOffset(8)] public int x; [FieldOffset(8)] public ushort vk; [FieldOffset(10)] public ushort scan; [FieldOffset(12)] public int y; [FieldOffset(12)] public uint kf; [FieldOffset(16)] public uint data; [FieldOffset(20)] public uint flags; }
  public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll")] static extern uint SendInput(uint n, I[] all, int size);
  [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
  public static bool Aware() { return SetProcessDpiAwarenessContext((IntPtr)(-4)); }
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  public static string Front() { var s = new StringBuilder(200); GetClassNameW(GetForegroundWindow(), s, 200); return s.ToString(); }
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(byte[] b);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(byte[] b);
  static byte[] Info(int type, int size) { int p, m; GetDisplayConfigBufferSizes(2, out p, out m); byte[] ps = new byte[p * 72], ms = new byte[m * 64], b = new byte[size]; int e = QueryDisplayConfig(2, ref p, ps, ref m, ms, IntPtr.Zero); if (e != 0 || p == 0) throw new Exception("no display: " + e); BitConverter.GetBytes(type).CopyTo(b, 0); BitConverter.GetBytes(size).CopyTo(b, 4); Array.Copy(ps, 0, b, 8, 12); return b; }
  // As the slider in the system's settings: steps from what is recommended.
  public static string Scales() { byte[] b = Info(-3, 32); int e = DisplayConfigGetDeviceInfo(b); return e + ": " + BitConverter.ToInt32(b, 20) + " " + BitConverter.ToInt32(b, 24) + " " + BitConverter.ToInt32(b, 28); }
  public static int Scale(int step) { byte[] b = Info(-4, 24); BitConverter.GetBytes(step).CopyTo(b, 20); return DisplayConfigSetDeviceInfo(b); }
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int how);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int t, uint f);
  [DllImport("user32.dll")] static extern short VkKeyScanW(char c);
  [DllImport("user32.dll")] static extern uint MapVirtualKeyW(uint c, uint how);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeoutW(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint ms, out IntPtr r);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettingsW(byte[] m, uint f);
  public static bool Mode(int w, int h) { byte[] m = new byte[220]; m[68] = 220; for (int i = 0; EnumDisplaySettingsW(null, i, m); i++) if (BitConverter.ToInt32(m, 172) == w && BitConverter.ToInt32(m, 176) == h && ChangeDisplaySettingsW(m, 0) == 0) return true; return false; }
  public static string Title(IntPtr h) { var s = new StringBuilder(300); GetWindowTextW(h, s, 300); return s.ToString(); }
  public static List<IntPtr> All(string c) { var l = new List<IntPtr>(); IntPtr h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, c, null)) != IntPtr.Zero) if (IsWindowVisible(h)) l.Add(h); return l; }
  static void Key(int vk, bool up) { var i = new I(); i.type = 1; i.vk = (ushort)vk; i.scan = (ushort)MapVirtualKeyW((uint)vk, 0); i.kf = (up ? 2u : 0u) | ((vk >= 0x21 && vk <= 0x2E) || vk == 0x5B ? 1u : 0u); SendInput(1, new[] { i }, 40); }
  static void Unit(char c) { var i = new I(); i.type = 1; i.scan = c; i.kf = 4; SendInput(1, new[] { i }, 40); i.kf = 6; SendInput(1, new[] { i }, 40); }
  public static void Type(string s, int ms) { foreach (char c in s) { short v = VkKeyScanW(c); if (v == -1 || c > 126) Unit(c); else { bool shift = (v & 0x100) != 0; if (shift) Key(0x10, false); Key(v & 0xFF, false); Key(v & 0xFF, true); if (shift) Key(0x10, true); } if (ms > 0) Thread.Sleep(ms); } }
  public static void Press(int[] keys, int times, int ms) { for (int n = 0; n < times; n++) { foreach (int k in keys) Key(k, false); for (int i = keys.Length - 1; i >= 0; i--) Key(keys[i], true); Thread.Sleep(ms); } }
  public static void Hold(int vk, bool up) { Key(vk, up); }
  public static void Burst(string s) { var l = new List<I>(); foreach (char c in s) foreach (uint up in new uint[] { 4, 6 }) { var i = new I(); i.type = 1; i.scan = c; i.kf = up; l.Add(i); } SendInput((uint)l.Count, l.ToArray(), 40); }
  static void Send(uint flags, int x, int y, uint data) { var i = new I(); i.flags = flags; i.x = x; i.y = y; i.data = data; SendInput(1, new[] { i }, 40); Thread.Sleep(15); }
  public static void To(int x, int y) { int w = GetSystemMetrics(0), h = GetSystemMetrics(1); Send(0x8001, (x * 65536 + w - 1) / w, (y * 65536 + h - 1) / h, 0); }
  public static void Down(uint b) { Send(b, 0, 0, 0); }
  public static void Click(int x, int y, int times) { To(x, y); To(x, y); while (times-- > 0) { Send(2, 0, 0, 0); Send(4, 0, 0, 0); } }
  public static void Drag(int x, int y, int tx, int ty, int rest) { To(x, y); To(x, y); Send(2, 0, 0, 0); for (int i = 1; i <= 10; i++) To(x + (tx - x) * i / 10, y + (ty - y) * i / 10); Thread.Sleep(rest); Send(4, 0, 0, 0); }
  public static void Wheel(int n) { int d = n > 0 ? 120 : -120; for (int i = 0; i < Math.Abs(n); i++) Send(0x800, 0, 0, (uint)d); }
  public static long Answers(IntPtr h) { IntPtr r; var t = Stopwatch.StartNew(); SendMessageTimeoutW(h, 0, IntPtr.Zero, IntPtr.Zero, 0, 60000, out r); return t.ElapsedMilliseconds; }
}
'@
"aware: $([D]::Aware())"; [void][D]::Mode(1920, 1080)
$at = "$env:TEMP\day"; New-Item -ItemType Directory -Force "$at\iytty", "$at\w", out | Out-Null; $env:APPDATA = $at; $env:LC_ALL = 'C.UTF-8'
$file = "$at\iytty\settings.txt"
$vk = @{ ctrl = 0x11; shift = 0x10; alt = 0x12; win = 0x5B; enter = 0x0D; esc = 0x1B; tab = 9; back = 8; del = 0x2E; up = 0x26; down = 0x28; left = 0x25; right = 0x27; home = 0x24; end = 0x23; pgup = 0x21; pgdn = 0x22; space = 0x20; plus = 0xBB; minus = 0xBD; comma = 0xBC }
foreach ($i in 1..12) { $vk["f$i"] = 0x6F + $i }; foreach ($c in [char[]]'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789') { $vk["$c".ToLower()] = [int]$c }
New-Item -Force HKCU:\Console | Out-Null; Set-ItemProperty HKCU:\Console WindowSize (24 * 65536 + 80) -Type DWord; Set-ItemProperty HKCU:\Console ScreenBufferSize (3000 * 65536 + 80) -Type DWord
$bash = '"C:\Program Files\Git\bin\bash.exe" -i -l'
$shells = [ordered]@{ ps5 = 'powershell.exe -NoLogo -NoProfile'; ps7 = 'pwsh.exe -NoLogo -NoProfile'; cmd = 'cmd.exe'; bash = $bash }
$script:n = 0
function Rest([int]$ms) { Start-Sleep -Milliseconds $ms }
function Set-It([string]$s) { [IO.File]::WriteAllText($file, $s) }
function Open-It([string]$cmd, [string]$dir = "$at\w") {
  $class = @{ iytty = 'iytty'; conhost = 'ConsoleWindowClass'; wt = 'CASCADIA_HOSTING_WINDOW_CLASS' }[$Term]; $old = [D]::All($class)
  $how = @{ FilePath = $Exe; WorkingDirectory = $dir; PassThru = $true }; if ($cmd) { $how.ArgumentList = $cmd }
  if ($Term -eq 'conhost') { $how.FilePath = 'conhost.exe' }; if ($Term -eq 'wt') { $how.FilePath = $Wt; $how.ArgumentList = "-w new -d `"$dir`" $cmd" }
  $script:p = Start-Process @how
  foreach ($i in 1..150) { Rest 100; $script:h = [D]::All($class) | Where-Object { $old -notcontains $_ } | Select-Object -First 1; if ($h) { break } }
  if (-not $h) { throw 'no window' }
  Rest 500; [void][D]::SetForegroundWindow($h); [void][D]::SetWindowPos($h, [IntPtr]::Zero, 100, 100, 0, 0, 5); Rest 1800; $script:w = [Windows.Automation.AutomationElement]::FromHandle($h)
}
function Shut { if ($Term -eq 'wt') { Get-Process WindowsTerminal | Where-Object { $_.Path -eq $Wt } | Stop-Process -Force; Rest 700 }; if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force; Rest 300 }; $c = Get-ChildItem $at -Recurse -Filter crash.txt; if ($c) { "CRASH"; Get-Content $c.FullName -Raw; Remove-Item $c.FullName } }
function Text { $f = $w.FindAll('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::IsTextPatternAvailableProperty), $true)); $a = @($f | Where-Object { $_.Current.HasKeyboardFocus }); if (-not $a) { $a = @($f) }; $a[0].GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1) -replace "`r" }
function Show([string]$what, [int]$last = 8) {
  Rest 450; $front = [D]::GetForegroundWindow() -eq $h
  "--- $what$(if (-not $front) { ' (NOT IN FRONT)' })"
  try { $l = (Text).TrimEnd() -split "`n"; if ($l.Count -gt $last) { $l = $l[(-$last)..-1] }; $l | ForEach-Object { "    |$_" } } catch { "    text: $_" }
}
function Shot([string]$name) { Rest 300; $script:n++; $r = New-Object D+R; [void][D]::GetWindowRect($h, [ref]$r); $b = New-Object Drawing.Bitmap ([Math]::Max($r.Ri - $r.L + 40, 1)), ([Math]::Max($r.B - $r.T + 40, 1)); $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L - 20, $r.T - 20, 0, 0, $b.Size); $b.Save("$PWD\out\$Term-$part-$('{0:d2}' -f $n)-$name.png"); $g.Dispose(); $b.Dispose(); "    [picture $n $name]" }
function K([string]$keys, [int]$times = 1, [int]$ms = 25) { foreach ($k in $keys -split ' ') { [D]::Press([int[]]@($k -split '\+' | ForEach-Object { $vk[$_] }), $times, $ms) } }
function T([string]$s, [int]$ms = 8) { [D]::Type($s, $ms) }
function Line([string]$s) { T $s; K 'enter' }
function Rect { $r = New-Object D+R; [void][D]::GetWindowRect($h, [ref]$r); $r }
# A cell's middle, counted from the window's edges: by the first row's place in the text.
function Cell([int]$col, [int]$row) { $r = Rect; , @([int]($r.L + $script:x0 + ($col + 0.5) * $script:cw), [int]($r.T + $script:y0 + ($row + 0.5) * $script:ch)) }
function Measure-It {
  $f = $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::IsTextPatternAvailableProperty), $true)); $t = $f.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
  $a = $t.DocumentRange.Clone(); [void]$a.MoveEndpointByRange('End', $a, 'Start'); [void]$a.MoveEndpointByUnit('End', 'Character', 10); $b = $a.GetBoundingRectangles()[0]; $r = Rect
  $script:cw = $b.Width / 10; $script:ch = $b.Height; if ($cw -lt 5) { $script:cw = $ch / 2 }; $script:x0 = $b.X - $r.L; $script:y0 = $b.Y - $r.T; "    cells of $cw x $ch from $x0, $y0"
}
function Copy-It { if ($Term -eq 'conhost') { K 'enter' } else { K 'ctrl+shift+c' }; Rest 300 }
function Paste-It { if ($Term -ne 'conhost') { K 'ctrl+shift+v' } else { K 'ctrl+v' }; Rest 500 }
function Clip { foreach ($i in 1..20) { try { $c = Get-Clipboard -Raw; break } catch { Rest 50 } }; "$c" -replace "`r", '\r' -replace "`n", "\n" }
function Has([string]$s) { foreach ($i in 1..20) { try { [Windows.Forms.Clipboard]::SetText($s); break } catch { Rest 50 } } }
function Until([string]$re, [int]$ms = 20000) { $t = [Diagnostics.Stopwatch]::StartNew(); while ($t.ElapsedMilliseconds -lt $ms) { try { if ((Text) -match $re) { return $t.ElapsedMilliseconds } } catch {}; Rest 40 }; "never ($ms)" }
function Tabs { @($w.FindAll('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ControlTypeProperty), ([Windows.Automation.ControlType]::TabItem))) | ForEach-Object { $_.Current.Name }) }
function Wide([int]$cols, [int]$rows) { $q = Rect; $dw = [int]($cols * $cw); $dh = [int]($rows * $ch); [D]::Drag($q.Ri - 2, $q.B - 2, $q.Ri - 2 + $dw, $q.B - 2 + $dh, 100); Rest 700 }
function Named([string]$name) { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $name)) }
function Click-It([string]$name) { $r = (Named $name).Current.BoundingRectangle; [D]::Click([int]($r.X + $r.Width / 2), [int]($r.Y + $r.Height / 2), 1) }

$base = "window-columns = 80`nwindow-rows = 24`n"
$tr = -join [char[]](0x11F, 0xFC, 0x15F, 0x131, 0xF6, 0xE7, 0x20, 0x130, 0x20, 0x20AC); $emoji = [char]::ConvertFromUtf32(0x1F600) + 'x' + [char]::ConvertFromUtf32(0x1F44D)
# Files to look at.
$u8 = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllLines("$at\w\big.txt", @(1..50000 | ForEach-Object { "line $_ of a long file with some words in it, as a log has them" }), $u8)
[IO.File]::WriteAllLines("$at\w\wide.txt", @(1..6 | ForEach-Object { "row $_ " + ((1..30 | ForEach-Object { "word$_" }) -join ' ') + ' end' }), $u8)
[IO.File]::WriteAllLines("$at\w\code.py", @(1..120 | ForEach-Object { "def f$_(a, b):`n    return a + b * $_  # $tr" }), $u8)
if (-not (Test-Path "$at\r")) {
  $ErrorActionPreference = 'Continue'
  git init -q "$at\r" 2>$null; Push-Location "$at\r"; git config user.email a@example.com; git config user.name A; git config core.autocrlf false
  foreach ($i in 1..60) { [IO.File]::WriteAllLines("$at\r\f.txt", @(1..60 | ForEach-Object { "row $_ $(if ($_ % 60 -eq $i % 60) { "changed in $i $tr" })" }), $u8); git add -A; git commit -q -m "commit $i $tr" }
  [IO.File]::AppendAllText("$at\r\f.txt", ("x" * 200) + "`n"); Pop-Location; $ErrorActionPreference = 'Stop'
}
$long = 'echo ' + ((1..22 | ForEach-Object { "part$_" }) -join ' ')

$do = [ordered]@{}
$do.edit = {
  foreach ($s in $shells.Keys) {
    "==== $s"; Set-It $base; Open-It $shells[$s]
    Line 'echo first'; T $long; Show "a long line"; K home; T 'X'; K del; Show 'X at its start, one deleted'; K 'back'; T 'e'; K end; K 'ctrl+left' 3; T 'Z'; Show 'Z three words before its end'; K enter; Show 'run' 6
    K up; Show 'up' 4; K up; Show 'up again' 4; K down; Show 'down' 4; K 'ctrl+back' 2; Show 'ctrl+back twice' 4; K esc; if ($s -eq 'bash') { K 'ctrl+u' }; Show 'esc' 4
    T 'cd C:\Prog'; if ($s -eq 'bash') { K 'ctrl+u'; T 'cd /c/Prog' }; K tab; Rest 500; Show 'tab' 4; K tab; Rest 300; Show 'tab again' 8; if ($s -ne 'bash') { K 'shift+tab'; Show 'shift+tab' 4 }; K 'ctrl+c'; Show 'ctrl+c' 4
    if ($s -eq 'cmd') { K f7; Show 'F7' 14; Shot 'f7'; K esc } else { K 'ctrl+r'; T 'fir'; Show 'ctrl+r fir' 4; K 'ctrl+r'; Show 'again' 4; K esc; if ($s -eq 'bash') { K 'ctrl+c' }; K esc; Show 'esc' 4 }
    T 'echo half'; K 'ctrl+c'; Show 'ctrl+c on a line' 4; T $tr; Show 'Turkish' 3; K 'left' 3; T 'q'; K 'back'; K end; T '!'; Show 'left, q, back, end, !' 3; K 'home'; T 'echo '; K enter; Show 'echoed' 4
    T 'abc def'; K 'shift+home'; Show 'shift+home' 3; Shot 'shift-home'; K del; Show 'deleted' 3; K 'ctrl+c'
    T 'one two three'; K 'ctrl+a'; Shot 'ctrl-a'; T 'N'; Show 'ctrl+a, N' 3; K 'ctrl+c'; K 'ctrl+l'; Show 'ctrl+l' 6
    if ($s -ne 'bash') { T 'dir /'; K 'ctrl+space'; Rest 600; Shot 'ctrl-space'; K esc; K 'ctrl+c' }
    Line 'exit'; Rest 1500; "ended: $($p.HasExited)"; Shut
  }
}
$do.select = {
  "==== select"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'
  Measure-It; Line 'cls & type wide.txt'; Rest 600; Shot 'wide'
  Show 'wide' 24
  $a = Cell 0 1; $b = Cell 79 3; [D]::Drag($a[0], $a[1], $b[0], $b[1], 200); Shot 'dragged'; Copy-It; "one wrapped line: $(Clip)"
  $a = Cell 0 1; $b = Cell 3 5; [D]::Drag($a[0], $a[1], $b[0], $b[1], 200); Copy-It; "to the next: $(Clip)"
  $a = Cell 8 1; [D]::Click($a[0], $a[1], 2); Copy-It; "double click: $(Clip)"; Rest 700
  [D]::Click($a[0], $a[1], 3); Rest 200; Copy-It; "three: $(Clip)"; Rest 700
  # Goes on with Shift.
  $a = Cell 0 1; $b = Cell 12 1; [D]::Drag($a[0], $a[1], $b[0], $b[1], 100); $c = Cell 30 1; [D]::Hold(0x10, $false); [D]::Click($c[0], $c[1], 1); [D]::Hold(0x10, $true); Rest 200; Shot 'shift-click'; Copy-It; "shift+click further: $(Clip)"
  if ($Term -eq 'iytty') { K esc }
  # The program is a full-screen one.
  Line 'cls & vim -u NONE code.py'; Rest 1500; Shot 'vim'; $a = Cell 0 2; $b = Cell 20 5; [D]::Drag($a[0], $a[1], $b[0], $b[1], 200); Shot 'vim-dragged'; Copy-It; "from vim: $(Clip)"
  T ':q!'; K enter; Rest 500; Show 'vim gone' 5
  # While output runs, and over the lower edge and the upper one.
  Line 'cls & powershell -NoProfile -Command "1..400 | % { \"tick $_ of it\"; sleep -m 15 }"'; [void](Until 'tick 30 ')
  $a = Cell 0 10; $b = Cell 12 12; [D]::Drag($a[0], $a[1], $b[0], $b[1], 1500); Shot 'while-output'; Rest 500; Copy-It; $c = Clip; "while output runs: $c"
  [void](Until 'tick 200 '); $a = Cell 5 15; $r = Rect; [D]::Drag($a[0], $a[1], $a[0], $r.T - 30, 1500); Shot 'over-the-top'; Copy-It; $c = Clip; "over the top, mouse at rest for 1.5 s: $(($c -split '\\n').Count) lines, from $($c.Substring(0, [Math]::Min(20, $c.Length)))"
  Rest 4500; K esc; Show 'after it' 5; Shot 'after'
  $r = Rect; $a = Cell 5 5; [D]::Drag($a[0], $a[1], $a[0], $r.T - 30, 2500); Copy-It; $c = Clip; "at rest over the top for 2.5 s, no output: $(($c -split '\\n').Count) lines"
  Shut
}
$do.paste = {
  foreach ($s in $shells.Keys) {
    "==== $s"; Set-It $base; Open-It $shells[$s]
    Has "echo '$tr'"; Paste-It; Show 'Turkish pasted' 3; K enter; Show 'run' 4
    Has "echo '$emoji'"; Paste-It; Show 'emoji pasted' 3; Shot 'emoji'; K left 2; T 'k'; K end; Show 'left 2, k' 3; Shot 'emoji-edited'; K enter; Show 'run' 4
    Has "echo one`r`necho two`r`n"; Paste-It; Shot 'two-lines'; if ($Term -eq 'iytty') { K enter }; Rest 500; Show 'two lines' 8; Shot 'two-lines-after'
    if ($s -ne 'cmd') { K 'ctrl+c' }
    Has "echo a`tb"; Paste-It; Show 'with a tab' 4; K 'ctrl+c'
    Has ("echo " + ('y' * 3000)); $t = [Diagnostics.Stopwatch]::StartNew(); Paste-It; [void][D]::Answers($h); Show 'three thousand letters' 3; K enter; Rest 500; Show 'run' 3
    Has "echo last line with its end`n"; Paste-It; Show 'one line with an end' 4
    Shut
  }
}
$do.flood = {
  $floods = [ordered]@{ ps5 = '1..3000000'; ps7 = '1..3000000'; cmd = 'for /L %i in (1,1,3000000) do @echo %i'; bash = 'yes "some words in a line"' }
  foreach ($s in $shells.Keys) {
    "==== $s"; Set-It $base; Open-It $shells[$s]
    Line $floods[$s]; Rest 1500; "the window answers in $([D]::Answers($h)) ms"; K 'ctrl+c'; T 'echo done'; K enter; "after ctrl+c the next command ran in $(Until '(?m)^done' 15000) ms"; Show 'ctrl+c' 6
    Line $floods[$s]; Rest 1000; $a = Rect; [D]::To($a.L + 200, $a.T + 200); [D]::Wheel(5); Rest 300; $one = (Text).Length; Shot 'scrolled'; Rest 700; Shot 'scrolled-later'; T 'x'; Shot 'typed'; K 'ctrl+c'; K back; Show 'typed x while it ran' 4
    Shut
  }
  "==== others"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'
  foreach ($c in 'type big.txt', 'dir /s C:\Windows', 'ping -t localhost', 'tree C:\Windows', 'more big.txt', 'findstr /n line big.txt', 'pause', 'set /p x=name:', 'python -c "import time; time.sleep(60)"', 'node -e "setInterval(()=>console.log(1),1)"', 'powershell -NoProfile -Command "while(1){1}"', 'timeout 60') {
    Line "cls & $c"; Rest 1800; K 'ctrl+c'; $t = [Diagnostics.Stopwatch]::StartNew(); Rest 300; Line 'echo ok%random:~0,0%ok'; "$c`: $(Until '(?m)^okok' 8000) ms"; if (-not ((Text) -match '(?m)^okok')) { Show 'stuck' 6; K 'ctrl+c'; K 'y enter' }
  }
  Shut
}
$do.full = {
  "==== full"; Set-It $base; Open-It $bash "$at\r"
  $r = Rect; function Wide([int]$dw, [int]$dh) { $q = Rect; [D]::Drag($q.Ri - 2, $q.B - 2, $q.Ri - 2 + $dw, $q.B - 2 + $dh, 100); Rest 600 }
  Line 'echo before; seq 1 30'; Line 'vim f.txt'; Rest 1500; Shot 'vim'; Wide -200 -100; Shot 'vim-small'; Wide 400 200; Shot 'vim-large'; T ':vsplit'; K enter; Shot 'vim-split'; K 'ctrl+plus' 2; Rest 500; Shot 'vim-larger-font'; K 'ctrl+0'; Rest 500; Shot 'vim-first-font'; T ':qa!'; K enter; Rest 600; Shot 'vim-gone'; Show 'vim gone' 6
  Line 'git log'; Rest 1200; Shot 'log'; Wide -300 0; Shot 'log-narrow'; [D]::To($r.L + 200, $r.T + 200); [D]::Wheel(-3); Shot 'log-wheel'; T '/commit 30'; K enter; Shot 'log-search'; Wide 300 0; T 'q'; Rest 300; Show 'log gone' 5
  Line 'git log --oneline --graph --stat -5 | cat'; Shot 'graph'; Line 'git diff'; Rest 800; T 'G'; Shot 'diff'; T 'q'; Line 'git log -p --color-words -2'; Rest 800; Shot 'log-p'; T 'q'
  Line 'clear; git diff | less -S'; Rest 700; K right; Shot 'less-S'; T 'q'; Show 'less gone' 4
  Line 'less +F ../w/big.txt'; Rest 900; K 'ctrl+c'; Rest 300; T 'q'; Rest 300; Show 'less +F, ctrl+c, q' 4
  Line 'vim f.txt'; Rest 1000; K 'ctrl+z'; Rest 500; Show 'ctrl+z' 5; Line 'fg'; Rest 800; Shot 'fg'; T ':q!'; K enter; Rest 400; Show 'over' 4
  Line 'vim f.txt'; Rest 1000; T 'i'; Has "one`n    two`n        three`n"; Paste-It; if ($Term -eq 'iytty') { Shot 'vim-paste'; K enter; Rest 300 }; Shot 'vim-pasted'; K esc; T ':q!'; K enter; Rest 500
  T $long; Wide -300 0; Shot 'line-narrow'; T ' more'; Wide 300 0; K home; T '#'; Show 'a long line, narrower, wider' 6; K enter; Show 'run' 4
  Line 'python -c "x=input(); print(len(x))"'; Rest 700; T $tr; K enter; Show 'python reads Turkish' 4
  Line 'winpty python -q'; Rest 1200; Line 'print("a"*3)'; K up; Show 'python up' 5; K 'ctrl+c'; K 'ctrl+z enter'; Rest 500; Show 'python left' 4
  Shut
}
$do.shells = {
  # PowerShell and cmd with a resized window, and full-screen programs from them.
  foreach ($s in 'ps5', 'ps7', 'cmd') {
    "==== $s"; Set-It $base; Open-It $shells[$s] "$at\r"
    function Wide([int]$dw, [int]$dh) { $q = Rect; [D]::Drag($q.Ri - 2, $q.B - 2, $q.Ri - 2 + $dw, $q.B - 2 + $dh, 100); Rest 600 }
    Line 'git log'; Rest 1500; Shot 'log'; T ' '; T 'q'; Rest 400; Show 'log gone' 4
    Line 'git log --stat --color=always | more'; Rest 900; Shot 'more'; T ' '; T 'q'; Rest 300; K 'ctrl+c'; Rest 300; Show 'more gone' 3
    Line 'dir C:\Windows'; Rest 1200; Shot 'dir'; Wide -250 -120; Shot 'dir-narrow'; Wide 250 120; Shot 'dir-back'; Show 'dir back' 6
    T $long; Wide -300 0; Shot 'line-narrow'; T 'Q'; Wide 300 0; K home; T 'echo '; Show 'a long line, narrower, wider' 6; Shot 'line-back'; K enter; Show 'run' 6
    foreach ($c in 'python', 'node') { Line $c; Rest 2000; Line "print('$tr')".Replace('print', $(if ($c -eq 'node') { 'console.log' } else { 'print' })); K up; Show "$c, up" 6; K 'ctrl+c'; Rest 200; K 'ctrl+d'; if ($c -eq 'python') { K 'ctrl+z enter' }; Rest 700; Show "$c left" 4 }
    Line 'cls'; Shot 'cls'; Line 'exit'; Rest 1500; "ended: $($p.HasExited)"; Shut
  }
}
$do.tabs = {
  if ($Term -ne 'iytty') { return }
  "==== tabs"; Set-It $base; Open-It 'cmd.exe'
  K 'ctrl+shift+t' 11 30; T 'echo typed at once'; K enter; Rest 4000; "tabs: $((Tabs).Count)"; Show 'typed at once after 11 new tabs' 6; Shot 'twelve'
  foreach ($i in 1..11) { K 'ctrl+tab' 1 30 }; Rest 500; Show 'eleven on' 4
  Line 'ping -t localhost'; Rest 1200; Shot 'busy'; K 'ctrl+shift+w'; Rest 500; Shot 'asks'; K esc; Rest 1500; Show 'esc' 3; K 'ctrl+shift+w'; K enter; Rest 800; "tabs: $((Tabs).Count)"
  foreach ($i in 1..10) { K 'ctrl+shift+w' 1 40 }; Rest 2500; "tabs: $((Tabs).Count), window $([D]::IsWindow($h))"; Show 'one left' 4; T 'echo here'; K enter; Show 'keys' 4; Shot 'one-left'
  # Tabs in a narrow window, dragged, closed by their crosses.
  K 'ctrl+shift+t' 5 200; Rest 1500; Shot 'six'; $names = Tabs; "names: $($names -join ' / ')"
  Shut
}
$do.pstabs = {
  if ($Term -ne 'iytty') { return }
  "==== PowerShell tabs"; Set-It "$($base)shell = powershell.exe -NoLogo -NoProfile`n"; Open-It ''
  Line 'cd C:\Windows\System32'; Rest 500; K 'ctrl+shift+t'; T 'echo early'; K enter; Rest 3000; Show 'typed while the shell starts' 5; "names: $((Tabs) -join ' / ')"
  Line 'sleep 3; dir nowhere'; K 'ctrl+tab'; Rest 4500; Shot 'behind-failed'; Line 'exit'; Rest 1500; Show 'the other' 4
  K 'alt+shift+d'; Rest 1500; T 'dir'; K enter; Rest 1000; Shot 'panes'; K 'alt+left'; T 'echo left'; K enter; Rest 500; Shot 'panes-left'; K 'ctrl+shift+w'; Rest 700; Show 'pane closed' 3; Shut
}
$do.settings = {
  if ($Term -ne 'iytty') { return }
  "==== settings"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line 'dir C:\Windows\System32\drivers'; Rest 800
  Set-It "$($base)theme = light`nfont-size = 14`n"; Rest 800; Shot 'light-14'; Set-It "$($base)theme = nosuch`nfont-size = big`nblah = 1`nkey-copy = q`n"; Rest 800; Shot 'wrong'; Show 'wrong' 4
  T 'x'; Rest 300; Shot 'typed-after-wrong'; K back
  [IO.File]::WriteAllText($file, "$($base)font-size = 9`n", [Text.Encoding]::Unicode); Rest 800; Shot 'utf16'; [IO.File]::WriteAllText($file, "$($base)font-size = 9`n", (New-Object Text.UTF8Encoding $true)); Rest 800; Shot 'utf8-bom'
  Remove-Item $file; Rest 900; Shot 'file-gone'; Set-It "$($base)font-size = 16`n"; Rest 900; Shot 'file-back-16'
  K 'ctrl+plus' 3 150; Shot 'larger'; Set-It "$($base)font-size = 16`ncursor-shape = underline`n"; Rest 800; Shot 'larger-then-settings'; K 'ctrl+0'; Rest 400; Shot 'first-size'
  Remove-Item "$at\iytty" -Recurse -Force; Rest 700; New-Item -ItemType Directory "$at\iytty" | Out-Null; Set-It "$($base)theme = light`n"; Rest 1500; Shot 'folder-gone-and-back'
  K 'ctrl+comma'; Rest 700; Shot 'screen'; Set-It "$($base)theme = dark`nopacity = 0.8`n"; Rest 900; Shot 'screen-changed-outside'; K esc; Rest 300; Shot 'screen-esc'; Shut
}
$do.gone = {
  if ($Term -ne 'iytty') { return }
  "==== a folder that is gone"; New-Item -ItemType Directory -Force "$at\gone" | Out-Null; Set-It "$($base)start-folder = $at\gone`nshell = cmd.exe`n"; Remove-Item "$at\gone"; Open-It ''; Show 'start-folder is gone' 5; Shot 'gone'; Shut
  New-Item -ItemType Directory -Force "$at\gone2\in" | Out-Null; Set-It "$($base)shell = cmd.exe`n"; Open-It ''; Line "cd /d $at\gone2\in"; Rest 300; Line "cd .. & rmdir in & cd /d $at\gone2"; Shut
  Open-It 'powershell.exe -NoLogo -NoProfile'; Line "cd $at\gone2\in"; Rest 400; Remove-Item "$at\gone2" -Recurse -Force -ErrorAction SilentlyContinue; Rest 500; K 'ctrl+shift+t'; Rest 2500; "tabs: $((Tabs) -join ' / ')"; Show 'a tab from a folder that is gone' 5; Shot 'gone-tab'; Shut
  "==== a shell that is gone"; Set-It "$($base)shell = C:\nosuch\sh.exe -l`n"; Open-It ''; Show 'the shell is gone' 6; Shot 'no-shell'; K enter; Rest 500; "window $([D]::IsWindow($h)), ended $($p.HasExited)"; Shut
  Set-It "$($base)shell = cmd.exe`n"; Open-It ''; Line 'echo one'; Set-It "$($base)shell = nosuch.exe`n"; Rest 900; K 'ctrl+shift+t'; Rest 1500; "tabs: $((Tabs) -join ' / ')"; Show 'a tab with the shell gone' 6; Shot 'no-shell-tab'
  Set-It "$($base)shell = powershell.exe -NoLogo -NoProfile`n"; Rest 900; K 'ctrl+shift+t'; Rest 2500; "tabs: $((Tabs) -join ' / ')"; T 'echo back'; K enter; Show 'and with one that is there' 5; Shot 'shell-back'; Shut
  "==== wrong from the start"; Set-It "$($base)theme = nosuch`nfont = No Such Font`nfont-size = -3`nopacity = 7`nwindow-columns = 0`nshell = cmd.exe`nnonsense`n= 4`n"; Open-It ''; Show 'wrong from the start' 10; Shot 'wrong-start'; T 'echo works'; K enter; Show 'works' 4; Shut
  "==== saved while open"; Set-It "$($base)shell = cmd.exe`n"; Open-It ''; Line 'dir'; foreach ($i in 1..30) { Set-It "$($base)shell = cmd.exe`nfont-size = $(10 + $i % 6)`n"; Rest 20 }; Set-It "$($base)shell = cmd.exe`nfont-size = 15`n"; Rest 1000; Shot 'thirty-saves-15'
  [IO.File]::WriteAllText("$file.tmp", "$($base)shell = cmd.exe`nfont-size = 10`ntheme = iytty-light`n"); [IO.File]::Replace("$file.tmp", $file, [NullString]::Value); Rest 1000; Shot 'replaced-light-10'
  Remove-Item $file; [IO.File]::WriteAllText("$file.tmp", "$($base)shell = cmd.exe`nfont-size = 13`n"); Rename-Item "$file.tmp" 'settings.txt'; Rest 1000; Shot 'renamed-dark-13'
  $f = [IO.File]::Open($file, 'Create', 'Write', 'None'); $b = [Text.Encoding]::ASCII.GetBytes("$($base)shell = cmd.exe`n# mine`nfont-size = 16`n"); $f.Write($b, 0, 40); $f.Flush(); Rest 700; Shot 'half-written'; $f.Write($b, 40, $b.Length - 40); $f.Close(); Rest 1200; Shot 'written-16'
  K 'ctrl+comma'; Rest 900; Shot 'screen'; Set-It "$($base)shell = cmd.exe`n# mine`nfont-size = 14`nscrollback = 5000`n"; Rest 900; try { Click-It 'dracula' } catch { "no dracula: $_" }; Rest 900; Shot 'screen-dracula'; '--- the file'; (Get-Content $file) | ForEach-Object { "    |$_" }; K esc; Rest 500; Shot 'screen-left'; Shut
}
$do.psrl = {
  # A long line, narrower and wider by so many columns, then to its start.
  foreach ($s in 'ps5', 'ps7') {
    foreach ($by in 20, 30, 42) {
      foreach ($how in 'narrow', 'wide', 'typed') {
        "==== $s, $by columns fewer, $how"; Set-It $base; Open-It $shells[$s] "$at\w"; $script:cw = if ($Term -eq 'conhost') { 8 } else { 9 }; $script:ch = 16
        Line '1..30'; Rest 700; T $long; Wide (-$by) 0; if ($how -eq 'typed') { T 'Q' }; if ($how -ne 'narrow') { Wide $by 0 }; Show 'before' 4; K home; T 'X'; Show 'home, X' 4; Shot "$s-$by-$how"; K end; T 'Z'; Show 'end, Z' 4; Shut
      }
    }
  }
}
$do.emoji = {
  foreach ($s in 'ps7', 'ps5') {
    "==== $s"; Set-It $base; Open-It $shells[$s]; Line '"$((Get-Module PSReadLine).Version) $($PSVersionTable.PSVersion)"'; Show 'versions' 3
    foreach ($n in 1..4) { Line 'cls'; Has "'$emoji'"; Paste-It; K left $n; T 'k'; Show "pasted, left $n, k" 6; K end; T 'e'; Show 'end, e' 6; Shot "$s-pasted-$n"; K 'ctrl+c'; Rest 300 }
    Line 'cls'; T "'$emoji'"; K left 2; T 'k'; Show 'typed, left 2, k' 6; K 'ctrl+c'; Line 'cls'; T "'$emoji'"; K left; K back; Show 'typed, left, back' 6; Shot "$s-back"; K enter; Show 'run' 6; Shut
  }
}
[IO.File]::WriteAllText("$at\w\bar.py", @'
import sys, time
how, w = sys.argv[1], int(sys.argv[2])
sys.stdout.reconfigure(encoding='utf-8', newline='')
o = sys.stdout
if how == 'many': o.write('\n' * 3)
for i in range(61):
    n = i * (w - 5) // 60; bar = '\u2588' * n + '\u2591' * (w - 5 - n) + ' %3d%%' % (i * 100 // 60)
    if how == 'cr': o.write('\r' + bar)
    elif how == 'erase': o.write('\x1b[2K\x1b[1G' + bar)
    elif how == 'winget': o.write('\x1b[?25l\r  \x1b[38;2;0;120;212m' + bar[:-5] + '\x1b[0m  %d.0 MB / 60.0 MB' % i)
    elif how == 'many': o.write('\x1b[3A' + ''.join('\r\x1b[K%s %s\n' % (k, bar) for k in 'abc'))
    o.flush(); time.sleep(.05)
o.write('\x1b[?25h' + ('' if how == 'many' else '\n') + 'over\n')
'@, $u8)
$do.slow = {
  # The halves of an emoji one after the other.
  foreach ($s in 'ps5', 'ps7', 'bash', 'cmd') { foreach ($ms in 0, 20, 60) {
    "==== $s, $ms ms apart"; Set-It $base; Open-It $shells[$s]; T "'$([char]0x11F)$([char]::ConvertFromUtf32(0x1F600))x'" $ms; Rest 1500; Show 'typed' 3; $l = (Text).TrimEnd(); "units: $(($l.Substring([Math]::Max(0, $l.Length - 9)).ToCharArray() | ForEach-Object { '{0:x}' -f [int]$_ }) -join ' ')"; Shot "$s-$ms"; T 'y'; Rest 300; Show 'and y' 3; Shut
  } }
}
$do.edge = {
  # An emoji between two letters at the right edge, typed in one go and slowly.
  foreach ($s in 'ps5', 'ps7', 'bash') { foreach ($left in 3, 2, 1) { foreach ($way in 'burst', 'slow', 'pasted') {
    "==== $s, $left left, $way"; Set-It $base; Open-It $shells[$s]; $l = ((Text).TrimEnd() -split "`n")[-1].Length + 1; T ('q' * (80 - $left - $l)); Rest 500
    $x = [char]::ConvertFromUtf32(0x1F600) + "'"; if ($way -eq 'burst') { [D]::Burst($x) } elseif ($way -eq 'slow') { T $x 30 } else { Has $x; Paste-It }; Rest 1000; Show 'alone' 1; T 'z'; Rest 400; Show 'and z' 1; Shot "$s-$left-$way"; Shut
  } } }
}
$do.wrap = {
  # As tools/reader.ps1 does it: a prompt so long that the emoji meets the edge, on a fresh screen and on a full one.
  foreach ($s in 'powershell -NoProfile -NoLogo', 'pwsh -NoProfile -NoLogo') { foreach ($cp in 65001, 437) { foreach ($full in 0, 1) { foreach ($left in 0, 1) {
    "==== $($s.Substring(0, 4)), $cp, full $full, $left left"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line "chcp $cp"; Line $s; Rest 3000
    Line "function prompt { 'P' * $(75 - $left) + '>> ' }"; Rest 500; if ($full) { Line '1..40'; Rest 800 }
    [D]::Burst("'$([char]0x11F)$([char]::ConvertFromUtf32(0x1F600))'"); Rest 1200; Show 'alone' 3; Shot "$($s.Substring(0, 4))-$cp-$full-$left"; T 'z'; Rest 500; Show 'and z' 3; Shut
  } } } }
}
$do.page = {
  # PowerShell from a cmd whose code page is UTF-8, in a narrow window and in a usual one.
  foreach ($s in 'powershell -NoProfile', 'pwsh -NoProfile -NoLogo') { foreach ($way in 'typed', 'pasted') { foreach ($cp in 437, 65001) {
    "==== $s, $way, $cp"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line "chcp $cp"; Line $s; Rest 3000
    $x = "'$([char]0x11F)$([char]::ConvertFromUtf32(0x1F600))'"; if ($way -eq 'typed') { T $x } else { Has $x; Paste-It }; Rest 1000; Show 'alone' 1; T 'z'; Rest 500; Show 'and z' 2; K enter; Rest 700; Show 'run' 6; Shot "$($s.Substring(0, 4))-$way-$cp"; Shut
  } } }
  "==== bash at the edge"; Set-It $base; Open-It $bash; foreach ($n in 1..3) { $x = 'q' * 77 + [char]::ConvertFromUtf32(0x1F600); Has $x; Paste-It; Rest 1000; Show 'pasted' 2; Shot "edge-$n"; T 'z'; Rest 500; Show 'and z' 2; K 'ctrl+c' }; Shut
}
$do.progress = {
  $env:PIP_DISABLE_PIP_VERSION_CHECK = 1; Remove-Item "$at\w\x*" -Recurse -Force -ErrorAction SilentlyContinue
  foreach ($s in 'ps7', 'cmd') {
    "==== bars in $s"; Set-It $base; Open-It $shells[$s]; Measure-It
    foreach ($b in 'cr 60', 'cr 80', 'cr 100', 'erase 80', 'winget 50', 'many 70') { Line 'cls'; Line "python bar.py $b"; Rest 2200; Shot "$s-$b"; Rest 2500; Show "bar $b" 8 }
    foreach ($b in 'cr 60', 'winget 50', 'many 70') { Line 'cls'; Line "python bar.py $b"; Rest 1000; Wide -30 0; Shot "$s-$b-narrower"; Rest 3500; Show "bar $b, narrower meanwhile" 10; Wide 30 0; Show 'wider again' 10; Shot "$s-$b-wider" }
    Shut
  }
  "==== tools"; Set-It $base; Open-It $shells.ps7
  Line 'cls'; Line 'curl.exe -L -o x.zip https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.1/MinGit-2.47.1-64-bit.zip'; Rest 900; Shot 'curl'; Rest 5000; Show 'curl' 8
  Line 'cls'; Line 'curl.exe -# -L -o x.zip https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.1/MinGit-2.47.1-64-bit.zip'; Rest 900; Shot 'curl-bar'; Rest 5000; Show 'curl -#' 6
  Line 'cls'; Line 'python -m pip install --no-deps --no-cache-dir --target xpip numpy'; Rest 2500; Shot 'pip'; Rest 15000; Show 'pip' 10; Shot 'pip-done'
  Line 'cls'; Line 'npm install --prefix xnpm typescript eslint'; Rest 1500; Shot 'npm'; Rest 14000; Show 'npm' 10; Shot 'npm-done'
  Line 'cls'; Line 'git clone --progress https://github.com/iyilang/iyi xgit'; Rest 1500; Shot 'clone'; Rest 9000; Show 'git clone' 10
  Line 'cls'; Line 'winget search vim'; Rest 1500; Shot 'winget'; Rest 9000; Show 'winget' 6; Shut
  foreach ($s in 'ps7', 'ps5') {
    "==== Write-Progress in $s"; Set-It $base; Open-It $shells[$s]; Measure-It; Line 'dir C:\Windows'; Rest 1200
    $c = '1..60 | % { Write-Progress Copying "file $_" -PercentComplete ($_*1.6); if ($_ % 10 -eq 0) { "at $_" }; sleep -m 60 }'
    Line $c; Rest 2000; Shot "$s"; Rest 5000; Show 'after' 10; Shot "$s-after"
    Line $c; Rest 1800; Wide -30 -5; Shot "$s-narrower"; Rest 5000; Show 'after, narrower meanwhile' 14; Wide 30 5; Show 'wider again' 14; Shot "$s-wider"; Shut
  }
}
$do.find = {
  if ($Term -ne 'iytty') { return }
  "==== find"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line 'type big.txt'; [void](Until 'line 50000 '); Rest 300
  K 'ctrl+shift+f'; T 'line 1234 '; Rest 900; Shot 'found'; K enter; Shot 'next'; K esc; Shot 'esc'; T 'echo back'; Shot 'typed'; K enter; Show 'typed' 3
  Line 'powershell -NoProfile -Command "1..600 | % { \"tick $_ of it\"; sleep -m 10 }"'; [void](Until 'tick 50 '); K 'ctrl+shift+f'; T 'tick 40 '; Rest 700; Shot 'while'; K enter; Rest 1500; Shot 'while-later'; K esc; Rest 5000; Shot 'over'; Show 'over' 3
  K 'shift+pgup' 3; Shot 'pgup'; K 'ctrl+shift+pgup'; Shot 'prompt-up'; T 'a'; Shot 'typed-shows-the-end'; Shut
}
$do.window = {
  "==== window"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line 'type wide.txt'; Rest 500; Shot 'usual'
  function Where-It([string]$what) { Rest 900; $r = Rect; "$what`: $($r.L),$($r.T) $($r.Ri - $r.L)x$($r.B - $r.T), in front: $([D]::Front())" }
  function Again { K esc; [void][D]::ShowWindow($h, 9); [void][D]::SetForegroundWindow($h); [void][D]::SetWindowPos($h, [IntPtr]::Zero, 100, 100, 0, 0, 5); Rest 700 }
  foreach ($keys in 'win+up win+down win+down win+up', 'win+down win+up', 'win+left win+right win+right', 'win+right win+up win+down win+down win+down', 'win+left win+up win+up', 'win+m win+shift+m', 'win+d win+d') { "--- $keys"; foreach ($k in $keys -split ' ') { K $k; Where-It "$k" }; Again }
  Show 'after all of it' 24; Shot 'after-all'
  # The mouse at rest past the lower edge, in a maximized window looked back in.
  Line 'cls & type big.txt'; [void](Until 'line 50000 '); Rest 500; [void][D]::ShowWindow($h, 3); Rest 900; Measure-It; $r = Rect; [D]::To(600, 400); [D]::Wheel(30); Rest 500; Shot 'maximized-back'
  [D]::Drag(600, 700, 600, 1078, 2500); Shot 'maximized-dragged'; if ($Term -eq 'conhost') { K enter } else { Copy-It }; $c = Clip; "dragged past the lower edge, 2.5 s at rest: $(($c -split '\\n').Count) lines, $($c.Substring(0, [Math]::Min(50, $c.Length)))"
  K esc; [void][D]::ShowWindow($h, 9); Rest 500; Shut
}
$do.scale = {
  "==== scale: $([D]::Scales())"; Set-It $base; Open-It 'cmd.exe /k prompt $g$s'; Line 'type wide.txt'; Rest 500; Measure-It; Shot 'usual'; Show 'before' 24
  foreach ($step in 1, 2, 0) { "--- step $step`: $([D]::Scale($step))"; Rest 2500; $r = Rect; "dpi $([D]::GetDpiForWindow($h)), $($r.L),$($r.T) $($r.Ri - $r.L)x$($r.B - $r.T)"; Measure-It; Shot "step-$step" }
  Show 'back' 24; T 'echo x'; K enter; Show 'echo' 3; Shut
  # Maximized, and with the menu and the settings open.
  Open-It 'cmd.exe /k prompt $g$s'; Line 'type wide.txt'; [void][D]::ShowWindow($h, 3); Rest 700; [void][D]::Scale(2); Rest 2500; Shot 'maximized-large'; [void][D]::ShowWindow($h, 9); Rest 700; Shot 'restored-large'; if ($Term -eq 'iytty') { K 'ctrl+comma'; Rest 700; Shot 'settings-large' }; [void][D]::Scale(0); Rest 2500; Shot 'first'; Shut
}
foreach ($part in $Parts) { "######## $part"; try { & $do[$part] } catch { "BROKEN: $_ $($_.ScriptStackTrace)"; Shut } }
