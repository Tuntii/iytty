# Reads iytty from another process as a screen reader does, through Windows' own UI Automation
# client. It takes the keyboard: not for a PC that somebody works at.
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
$libs = 'UIAutomationClient', 'UIAutomationTypes', 'WindowsBase'
Add-Type -AssemblyName $libs
Add-Type -ReferencedAssemblies $libs -TypeDefinition @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Automation;
public static class Reader {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  public static IntPtr Find(int pid) { IntPtr h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) return h; } return h; }
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  public static void Press(params int[] keys) { foreach (int k in keys) { keybd_event((byte)k, 0, 0, UIntPtr.Zero); Thread.Sleep(20); } Array.Reverse(keys); foreach (int k in keys) { keybd_event((byte)k, 0, 2, UIntPtr.Zero); Thread.Sleep(20); } }
  [StructLayout(LayoutKind.Explicit, Size=40)] struct Input { [FieldOffset(0)] public int type; [FieldOffset(10)] public ushort unit; [FieldOffset(12)] public uint flags; }
  [DllImport("user32.dll")] static extern uint SendInput(uint n, Input[] all, int size);
  // Letters that no key sends, as the emoji panel and a touch keyboard do.
  public static void Send(string s) { var all = new List<Input>(); foreach (char c in s) foreach (uint up in new uint[] { 0, 2 }) all.Add(new Input { type = 1, unit = c, flags = 4 | up }); SendInput((uint)all.Count, all.ToArray(), 40); }
  static List<string> all = new List<string>();
  static void Add(string s) { lock (all) all.Add(s); }
  public static string Take() { lock (all) { string s = string.Join("; ", all); all.Clear(); return s; } }
  public static void Listen(AutomationElement window) {
    Automation.AddAutomationFocusChangedEventHandler((s, e) => { try { Add("focus " + ((AutomationElement)s).Current.ClassName); } catch (ElementNotAvailableException) { } });
    Automation.AddAutomationEventHandler(TextPattern.TextChangedEvent, window, TreeScope.Subtree, (s, e) => Add("text"));
    Automation.AddAutomationEventHandler(TextPattern.TextSelectionChangedEvent, window, TreeScope.Subtree, (s, e) => Add("cursor"));
    Automation.AddAutomationEventHandler(AutomationElementIdentifiers.NotificationEvent, window, TreeScope.Subtree, (s, e) => Add("said " + ((NotificationEventArgs)e).DisplayString));
  }
}
'@
$script:bad = 0
function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $what" } else { $script:bad++; "FAIL $what`n  got:  $got`n  want: $want" } }
function Hears([string]$what, [bool]$ok, [string]$heard) { if ($ok) { "ok   $what" } else { $script:bad++; "FAIL $what`: $(Show $heard)" } }
function Wait-For([string]$end) { foreach ($i in 1..100) { if ($t.DocumentRange.GetText(-1) -match "$end\s*$") { break }; Start-Sleep -Milliseconds 200 }; Start-Sleep -Milliseconds 500 }
# On Windows Server 2022 this client falls over with the piece it gets for the selection, from
# Windows' own console too. So there it does not ask for it.
$asks = [Environment]::OSVersion.Version.Build -ge 22000
function Long($r) { $r.CompareEndpoints([Windows.Automation.Text.TextPatternRangeEndpoint]::End, $r, [Windows.Automation.Text.TextPatternRangeEndpoint]::Start) }
function Show([string]$s) { $s -replace "`r`n", '|' }
$at = "$env:TEMP\iytty_reader"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
"window-columns = 60`nwindow-rows = 12`ncursor-blink = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$env:APPDATA = $at
[IO.File]::WriteAllLines("$at\some.txt", @("$([char]0xE7)ay oca$([char]0x11F)$([char]0x131) one two", '', ('long ' * 14).Trim(), 'last'), (New-Object Text.UTF8Encoding $false))
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k "chcp 65001 >nul & title Reader& prompt $g$s& cls"' -WorkingDirectory $at -PassThru
foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Reader]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
[void][Reader]::SetForegroundWindow($h); Start-Sleep 2
$w = [Windows.Automation.AutomationElement]::FromHandle($h)
$walk = [Windows.Automation.TreeWalker]::ControlViewWalker
$kids = @(); $k = $walk.GetFirstChild($w); while ($k) { $kids += $k; $k = $walk.GetNextSibling($k) }
$text = @($kids | Where-Object { $_.Current.ClassName -eq 'TermControl' })
Check 'one text in the window' $text.Count 1
$text = $text[0]; $c = $text.Current
Check 'what it is' "$($c.Name -replace '^Administrator: +'), $($c.LocalizedControlType), $($c.ControlType.ProgrammaticName), $($c.HasKeyboardFocus)" 'Reader, terminal, ControlType.Document, True'
Check 'the text has the keyboard' ([Windows.Automation.AutomationElement]::FocusedElement.Current.ClassName) 'TermControl'
Check 'up from it' $walk.GetParent($text).Current.ClassName 'iytty'
$t = $text.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
Check 'the text of an empty screen' (Show $t.DocumentRange.GetText(-1)) '|> '
[Reader]::Listen($w); [void][Reader]::Take()
[Reader]::Type($h, "type some.txt`r"); Wait-For 'last\s*>'
$heard = [Reader]::Take(); Check 'it is told that there is more text' ($heard -match 'text' -and $heard -match 'cursor') $true
Hears 'and gets the new text, without what was typed' ($heard -match 'said ' -and $heard -match 'one two' -and $heard -match 'last' -and $heard -notmatch 'some') $heard
$long = ('long ' * 14).Trim()
$all = "|> type some.txt|$([char]0xE7)ay oca$([char]0x11F)$([char]0x131) one two||$long|last||> "
Check 'all of the text' (Show $t.DocumentRange.GetText(-1)) $all
Check 'the first ten' (Show $t.DocumentRange.GetText(10)) '|> type s'
$u = [Windows.Automation.Text.TextUnit]
$r = $t.DocumentRange.Clone(); $r.ExpandToEnclosingUnit($u::Line); $lines = @($r.GetText(-1)); while ($r.Move($u::Line, 1)) { $lines += $r.GetText(-1) }
Check 'line by line' ($lines -join '|') "|> type some.txt|$([char]0xE7)ay oca$([char]0x11F)$([char]0x131) one two||$('long ' * 12)|long long|last||> "
if ($asks) { $r = $t.GetSelection()[0]; Check 'the cursor is an empty piece' (Long $r) 0; $r.ExpandToEnclosingUnit($u::Line) }
Check 'its line' $r.GetText(-1) '> '
Check 'to the line above the last' $r.Move($u::Line, -2) '-2'; Check 'and its text' $r.GetText(-1) 'last'
$b = $r.GetBoundingRectangles(); $box = $c.BoundingRectangle
Check 'one box around it' $b.Count 1
Check 'in the text' ($box.Contains($b[0]) -and $b[0].Height -gt 8 -and $b[0].Width -gt 16) $true
$q = $t.RangeFromPoint((New-Object Windows.Point ($b[0].X + 2), ($b[0].Y + 2))); $q.ExpandToEnclosingUnit($u::Word)
Check 'the word at a point' $q.GetText(-1) 'last'
Check 'the same piece' $q.CompareEndpoints([Windows.Automation.Text.TextPatternRangeEndpoint]::Start, $r, [Windows.Automation.Text.TextPatternRangeEndpoint]::Start) 0
$q.Select(); Start-Sleep -Milliseconds 300
if ($asks) { Check 'selected' $t.GetSelection()[0].GetText(-1) 'last' }
Check 'of a colour nothing is said' ($r.GetAttributeValue([Windows.Automation.TextPattern]::ForegroundColorAttribute) -eq [Windows.Automation.AutomationElement]::NotSupported) $true
Check 'the text around it' $r.GetEnclosingElement().Current.ClassName 'TermControl'
# A cursor that blinks, a selection or another window are no other text: what is typed for a
# password would be read out.
[Reader]::Press(0x1B); Start-Sleep -Milliseconds 500; [void][Reader]::Take()
$t.DocumentRange.Select(); Start-Sleep -Milliseconds 300; [Reader]::Press(0x10); Start-Sleep -Milliseconds 300
$heard = [Reader]::Take(); Check 'a selection is not another text' $heard 'cursor'
[Reader]::Type($h, "cls`r"); Start-Sleep -Milliseconds 500
Check 'a piece that is gone is the nearest there is' (Long $r) 0
# While a password is typed there is no other text, whether it shows as stars or not at all.
[Reader]::Type($h, "powershell -NoProfile -Command Read-Host -AsSecureString Word`r"); Wait-For 'Word:'; [void][Reader]::Take()
foreach ($l in 'a', 'b', 'c') { [Reader]::Type($h, $l); Start-Sleep -Milliseconds 300 }
$heard = [Reader]::Take(); Check 'stars' (Show $t.DocumentRange.GetText(-1)).EndsWith('***') $true
Check 'are no other text' ($heard -match 'text|said') $false
[Reader]::Type($h, "`r"); Wait-For '\n>'
# A line that does not show: how programs made with Go and Rust read one.
@'
Add-Type -Namespace W -Name C -MemberDefinition '[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n); [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);'
$k = [W.C]::GetStdHandle(-10); [Console]::Write('Key: '); [void][W.C]::SetConsoleMode($k, 3); [void][Console]::ReadLine(); [void][W.C]::SetConsoleMode($k, 7)
'@ | Out-File -Encoding ascii "$at\hidden.ps1"
[Reader]::Type($h, "powershell -NoProfile -ExecutionPolicy Bypass -File hidden.ps1`r"); Wait-For 'Key:'; $heard = [Reader]::Take()
Hears 'asked for a password' ($heard -match 'said Key:') "$heard, on the screen $(Show $t.DocumentRange.GetText(-1))"
Check 'the reader knows of what kind it is' $text.Current.IsPassword $true
foreach ($l in 'a', 'b', 'c') { [Reader]::Type($h, $l); Start-Sleep -Milliseconds 300 }
Check 'nothing is told of it' ([Reader]::Take()) ''
[Reader]::Type($h, "`r"); Wait-For '\n>'; Check 'then it is over' $text.Current.IsPassword $false
$word = "'$([char]0x11F)$([char]::ConvertFromUtf32(0x1F600))'"
[Reader]::Type($h, "powershell -NoProfile -NoExit cd C:\`r"); Wait-For 'PS C:.>'; [Reader]::Send($word); Start-Sleep 1
Check 'letters that no key sent' ((Show $t.DocumentRange.GetText(-1)) -replace '.*> ') $word
[Reader]::Type($h, "`rexit`r"); Wait-For '\n>'
[Reader]::Press(0x11, 0x10, 0x46); Start-Sleep -Milliseconds 500
Check 'the search box takes the keyboard' $text.Current.HasKeyboardFocus $false
function Focused { $f = [Windows.Automation.AutomationElement]::FocusedElement.Current; "$($f.Name), $($f.ControlType.ProgrammaticName -replace '.*\.')" }
function Named([string]$name) { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $name)) }
function Does([string]$name) { (Named $name).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep -Milliseconds 700 }
Check 'as a field' (Focused) 'Find, Edit'
[void][Reader]::Take(); [Reader]::Type($h, 'hidden'); Start-Sleep -Milliseconds 700
$v = (Named 'Find').GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern); Check 'what is typed in it' $v.Current.Value 'hidden'
$heard = [Reader]::Take(); Hears 'the line that was found' ($heard -match 'said > powershell .*hidden\.ps1') $heard
$v.SetValue('nowhere'); Start-Sleep -Milliseconds 700; $heard = [Reader]::Take(); Hears 'or that there is none' ($heard -match 'said not found') $heard
Does 'Close the search'
Check 'and gives it back' $text.Current.HasKeyboardFocus $true
# A note over the text, each time it comes: there is no Linux on GitHub's machines.
$none = 'No WSL distribution installed. Run: wsl --install'
foreach ($i in 1, 2) { [void][Reader]::Take(); [Reader]::Press(0x11, 0x10, 0x4C); Start-Sleep -Milliseconds 700; $heard = [Reader]::Take(); Hears "a note, time $i" $heard.Contains("said $none") $heard }
# What was found may be gone before it is said.
[Reader]::Type($h, "for /l %i in (1,1,3000) do @echo needle& cls`r"); [Reader]::Press(0x11, 0x10, 0x46); Start-Sleep -Milliseconds 300; [Reader]::Type($h, 'needle')
foreach ($i in 1..60) { [Reader]::Press(0x0D) }
Check 'found and gone' (Test-Path "$at\iytty\crash.txt") $false
[Reader]::Press(0x1B); [Reader]::Press(0x11, 0x43); Start-Sleep 1; [Reader]::Type($h, "cls`r"); Start-Sleep 1
# A second pane is a second text, and the first is still there.
[Reader]::Press(0x12, 0x10, 0xBB); Start-Sleep 1
$n = 0; $k = $walk.GetFirstChild($w); while ($k) { if ($k.Current.ClassName -eq 'TermControl') { $n++; if ($k.Current.HasKeyboardFocus) { $front = $n } }; $k = $walk.GetNextSibling($k) }
Check 'two panes' "$n, $front has the keyboard" '2, 2 has the keyboard'
Check 'each says which one it is' "$($text.Current.Name -replace '.*, '), $((Focused) -replace '^.*(?=, pane)')" 'pane 1 of 2, , pane 2 of 2, Document'
# Tabs, and what a press on them and on the buttons does.
$one = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ControlTypeProperty), ([Windows.Automation.ControlType]::TabItem)
function Tabs { @($w.FindAll('Descendants', $one)) }
function Chosen($t) { $t.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern) }
Check 'one tab is no list' (Tabs).Count 0
Does 'New tab'; Start-Sleep 1; $tabs = Tabs
Check 'two tabs, the second in front' (@($tabs | ForEach-Object { (Chosen $_).Current.IsSelected }) -join ' ') 'False True'
Check 'they lie side by side' ($tabs[0].Current.BoundingRectangle.Right -le $tabs[1].Current.BoundingRectangle.Left + 1 -and $tabs[0].Current.BoundingRectangle.Width -gt 20) $true
Check 'the first one is at its place' ([Windows.Automation.AutomationElement]::FromPoint((New-Object Windows.Point ($tabs[0].Current.BoundingRectangle.X + 20), ($tabs[0].Current.BoundingRectangle.Y + 12))).Current.Name) $tabs[0].Current.Name
(Chosen $tabs[0]).Select(); Start-Sleep -Milliseconds 700
Check 'the first in front' (@(Tabs | ForEach-Object { (Chosen $_).Current.IsSelected }) -join ' ') 'True False'
$last = $walk.GetFirstChild($tabs[1]); Check 'its button' $last.Current.ControlType.ProgrammaticName 'ControlType.Button'
$last.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep 1; Check 'closes it' (Tabs).Count 0
# The menu of shells: the keys go to its rows, whatever others are installed.
Does 'Open profile menu'; $rows = @((Named 'Profiles').FindAll('Children', [Windows.Automation.Condition]::TrueCondition) | ForEach-Object { $_.Current.Name })
Check 'the menu' "$(Focused), $(@($rows | Where-Object { $_ -in 'Windows PowerShell', 'Command Prompt' }) -join ', ')" 'Windows PowerShell, ListItem, Windows PowerShell, Command Prompt'
[Reader]::Press(0x28); Start-Sleep -Milliseconds 700; Check 'its next row' (Focused) "$($rows[1]), ListItem"
Does 'Open profile menu'; Check 'a second press closes it' "$($null -eq (Named 'Profiles'))$((Focused) -replace '^.*(?=, pane)')" 'True, pane 2 of 2, Document'
# With Shift a row's number opens a pane, which ends with its shell.
Does 'Open profile menu'; [Reader]::Press(0x10, (0x31 + [array]::IndexOf($rows, 'Command Prompt'))); Start-Sleep 2; Check 'with Shift a row opens a pane' ((Focused) -replace '^.*(?=, pane)') ', pane 3 of 3, Document'
[Reader]::Type($h, "exit`r"); Start-Sleep 2; Check 'and that is closed' ((Focused) -replace '^.*(?=, pane)') ', pane 2 of 2, Document'
Does 'Open profile menu'; (Chosen (Named 'Command Prompt')).Select(); Start-Sleep 2; Check 'a row opens a tab' "$((Tabs).Count), $($null -eq (Named 'Profiles'))" '2, True'
$walk.GetFirstChild((Tabs)[1]).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep 1; Check 'and that is closed' (Tabs).Count 0
# A question: it has the keyboard, and is answered.
[Reader]::Type($h, "ping -n 60 127.0.0.1`r"); Start-Sleep 2
$b = @($w.FindAll('Children', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ControlTypeProperty), ([Windows.Automation.ControlType]::Button))))
Check 'the buttons of the window' (@($b | ForEach-Object { $_.Current.Name }) -join ', ') 'New tab, Open profile menu, Minimize, Maximize, Close'
Does 'Close'; Start-Sleep -Milliseconds 300
Check 'it asks' (Focused) 'Close, Button'
$q = Named 'Close the window?'; $said = @(); $k = $walk.GetFirstChild($q); while ($k) { $said += $k.Current.Name; $k = $walk.GetNextSibling($k) }
Check 'all of the question' ($said -join ' | ') 'ping is still running. | Close | Cancel'
Does 'Cancel'; Check 'nothing was closed' "$($p.HasExited)$((Focused) -replace '^.*(?=, pane)')" 'False, pane 2 of 2, Document'
# The settings.
$file = "$at\iytty\settings.txt"
function Saved([string]$key) { (Get-Content $file -Encoding utf8 | Where-Object { $_ -match "^\s*$key\s*=" }) -join '; ' }
[Reader]::Press(0x11, 0xBC); Start-Sleep 1
Check 'the settings' (Focused) 'Colours, ListItem'
Check 'their pages' (@((Named 'Settings').FindAll('Children', [Windows.Automation.Condition]::TrueCondition) | ForEach-Object { $_.Current.Name }) -join ' ') 'Colours Text Cursor Window Title bar Heart Panes Shell Keys'
[void][Reader]::Take(); [Reader]::Press(0x11, 0x10, 0x4C); Start-Sleep -Milliseconds 700; $heard = [Reader]::Take(); Hears 'a note is seen there and told' ($null -ne (Named $none) -and $heard.Contains("said $none")) $heard
(Chosen (Named 'Text')).Select(); Start-Sleep -Milliseconds 700; Check 'another page' "$((Chosen (Named 'Text')).Current.IsSelected), $(Focused)" 'True, Text, ListItem'
$v = (Named 'Size').GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern); [void][Reader]::Take()
$v.SetValue('14'); Start-Sleep -Milliseconds 700; Check 'a number' "$($v.Current.Value), $(Focused), $(Saved 'font-size')" '14, Size, Spinner, font-size = 14'
$v.SetValue('900'); Start-Sleep -Milliseconds 700; $heard = [Reader]::Take()
Hears 'what is wrong with one' ($v.Current.Value -eq '14' -and $heard -match 'said .*(72|between|from)') $heard
[Reader]::Press(0x27); Start-Sleep -Milliseconds 700; $heard = [Reader]::Take(); Hears 'the arrow keys change it' ($heard -match 'said 14\.5') $heard
Does 'Reset Size'; Check 'and back' "$(Saved 'font-size')" ''
(Chosen (Named 'Cursor')).Select(); Start-Sleep -Milliseconds 700
$s = (Named 'Blinks').GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern); $was = $s.Current.ToggleState; $s.Toggle(); Start-Sleep -Milliseconds 700
Check 'a switch' "$($s.Current.ToggleState -ne $was), $(Saved 'cursor-blink')" "True, cursor-blink = $(if ($was -eq 'On') { 'off' } else { 'on' })"
(Chosen (Named 'underline')).Select(); Start-Sleep -Milliseconds 700
Check 'a choice' "$((Chosen (Named 'underline')).Current.IsSelected), $(Focused), $(Saved 'cursor-shape')" 'True, underline, RadioButton, cursor-shape = underline'
[Reader]::Press(0x1B); [Reader]::Press(0x1B); [Reader]::Press(0x1B); Start-Sleep -Milliseconds 700; Check 'back in the text' ((Focused) -replace '^.*(?=, pane)') ', pane 2 of 2, Document'
[Windows.Automation.Automation]::RemoveAllEventHandlers()
if ($p.HasExited) { "FAIL iytty is gone: $($p.ExitCode)"; $script:bad++ } else { Stop-Process -Id $p.Id -Force }
"$script:bad failed"; exit $script:bad
