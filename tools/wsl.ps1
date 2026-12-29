# iytty with a real Linux in WSL: what its window shows, does with keys and leaves behind.
# It installs a small distribution and takes the keyboard: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$env:WSL_UTF8 = '1'; [Console]::OutputEncoding = [Text.Encoding]::UTF8
$libs = 'UIAutomationClient', 'UIAutomationTypes', 'WindowsBase', 'System.Drawing'
Add-Type -AssemblyName $libs
Add-Type -ReferencedAssemblies $libs -TypeDefinition @'
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Threading;
public static class Desk {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  public static IntPtr Find(int pid, string c) { IntPtr h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, c, null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) return h; } return h; }
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(4); } }
  public static void Press(params int[] keys) { foreach (int k in keys) { keybd_event((byte)k, 0, 0, UIntPtr.Zero); Thread.Sleep(20); } Array.Reverse(keys); foreach (int k in keys) { keybd_event((byte)k, 0, 2, UIntPtr.Zero); Thread.Sleep(20); } }
  // What the heart looks like, as a number: with heart-animation off it stands still.
  public static uint Heart(IntPtr h) { R r; GetWindowRect(h, out r); using (var b = new Bitmap(28, 24)) { using (var g = Graphics.FromImage(b)) g.CopyFromScreen(r.L + 20, r.T + 12, 0, 0, b.Size); uint n = 17; for (int y = 0; y < b.Height; y++) for (int x = 0; x < b.Width; x++) n = n * 31 + (uint)b.GetPixel(x, y).ToArgb(); return n; } }
}
'@
$script:bad = 0
function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $what" } else { $script:bad++; "FAIL $what`n  got:  $got`n  want: $want" } }
$at = "$env:TEMP\iytty_wsl"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
$name = 'iytty-3.25'; $root = 'alpine-minirootfs-3.25.1-x86_64.tar.gz'
curl.exe -fsSL --retry 5 --retry-all-errors -o "$at\$root" "https://dl-cdn.alpinelinux.org/alpine/v3.25/releases/x86_64/$root"
if ((Get-FileHash "$at\$root").Hash -ne 'b1382140c8e6c1b83d2aa7a1e2f1ea96d049110e9e75f79ea64af63ec0fa5a53') { throw "$root is another file" }
wsl.exe --import $name "$at\linux" "$at\$root" --version 1 | Out-Null; if ($LASTEXITCODE) { throw 'WSL takes no distribution' }
# With bash, and in its file what docs/help.md says to put there.
$rc = [regex]::Match((Get-Content "$PSScriptRoot\..\docs\help.md" -Raw), '(?s)    __iytty_prompt\(\).*?PS0=[^\r\n]*').Value -replace '(?m)^    '
[IO.File]::WriteAllText("$at\rc", "$rc`nPS1='\w# '`n"); Push-Location $at
wsl.exe -d $name -- sh -c "apk add -q bash && sed -i '/^root/s:/bin/sh:/bin/bash:' /etc/passwd && tr -d '\r' < rc > /root/.bash_profile" | Out-Null; Pop-Location
if ($LASTEXITCODE) { throw 'no bash in it' }
$env:APPDATA = $at
$walk = [Windows.Automation.TreeWalker]::ControlViewWalker
function Open([string]$run, [string]$more = '') {
  "window-columns = 80`nwindow-rows = 16`ncursor-blink = off`nheart-animation = off`n$more" | Out-File -Encoding ascii "$at\iytty\settings.txt"
  $script:p = Start-Process $Exe -ArgumentList $run -WorkingDirectory C:\ -PassThru; [void]$p.Handle
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $script:h = [Desk]::Find($p.Id, 'iytty'); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Desk]::SetForegroundWindow($h); $script:w = [Windows.Automation.AutomationElement]::FromHandle($h)
}
function Text { $k = $walk.GetFirstChild($w); while ($k) { if ($k.Current.ClassName -eq 'TermControl' -and $k.Current.HasKeyboardFocus) { return $k.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1) -replace "`r`n", '|' }; $k = $walk.GetNextSibling($k) } }
# Types a line and gives what is there once that has come.
function Gives([string]$line, [string]$end) { [Desk]::Type($h, $line); foreach ($i in 1..100) { if ((Text) -match $end) { break }; Start-Sleep -Milliseconds 100 }; Start-Sleep -Milliseconds 500; Text }
function Face { $f = [Desk]::Heart($h); if ($faces[$f]) { $faces[$f] } else { 'another' } }
function Named([string]$name) { $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $name)) }
function Does([string]$name) { (Named $name).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep -Milliseconds 700 }

# What the heart's faces look like, at a prompt of Windows'.
$faces = @{}; Open 'cmd.exe /k prompt $g'; [void](Gives '' '>\s*$'); $faces[[Desk]::Heart($h)] = 'idle'
[void](Gives "ping -n 3 127.0.0.1`r" 'TTL='); Start-Sleep 1; $faces[[Desk]::Heart($h)] = 'busy'; Start-Sleep 2
[void](Gives "cmd /c exit 3`r" 'exit 3\|+>\s*$'); $faces[[Desk]::Heart($h)] = 'failed'; Check 'three faces' $faces.Count 3
Does 'Open profile menu'; $rows = @((Named 'Profiles').FindAll('Children', [Windows.Automation.Condition]::TrueCondition) | ForEach-Object { $_.Current.Name -replace ' \(default\).*' })
$has = @((wsl.exe -l -q) -replace "`0" | Where-Object { $_ }); Check 'the menu has what wsl lists' (@($rows | Where-Object { $_ -in $has } | Sort-Object) -join ', ') (($has | Sort-Object) -join ', '); Stop-Process -Id $p.Id -Force

# Within a shell of Windows', which has its own Ctrl+C before and after.
Open 'cmd.exe /k prompt $g'; [void](Gives '' '>\s*$'); [void](Gives "cls & wsl`r" '# $'); Check 'in cmd' (Face) 'idle'
[void](Gives "exit`r" '>\s*$'); [void](Gives "cls & ping -n 60 127.0.0.1`r" 'TTL='); [Desk]::Press(0x11, 0x43); Check 'Ctrl+C after it' ((Gives '' '\^C\|+>\s*$') -match '\^C\|+>\s*$') $true
$s = [Diagnostics.Stopwatch]::StartNew(); Does 'Close'; Check 'it closes soon' ($p.WaitForExit(10000) -and $s.ElapsedMilliseconds -lt 4000) $true

Open "--wsl $name"; [void](Gives '' '# $'); Check 'at the prompt' (Face) 'idle'
Check 'bash is there' (Gives "clear; echo `$WSL_DISTRO_NAME `$0`r" "$name -bash") "$name -bash|/mnt/c# "
[void](Gives "sleep 3`r" 'sleep 3\|'); Start-Sleep 1; Check 'while a command runs' (Face) 'busy'
[void](Gives '' '# $'); Check 'after it' (Face) 'idle'
[void](Gives "sh -c 'exit 3'`r" "3'\|\S+# $"); Check 'after one that failed' (Face) 'failed'
[void](Gives "clear; sleep 60`r" '^$'); Start-Sleep 1; [Desk]::Press(0x11, 0x43); Check 'Ctrl+C' (Gives '' '# $') '^C|/mnt/c# '
$word = "$([char]0xE7)ay $([char]0x11F) $([char]0x4E2D)"; Check 'letters' (Gives "clear; echo $word`r" "^$word") "$word|/mnt/c# "
[void](Gives "clear; stty size`r" '^16 80'); [void][Desk]::SetWindowPos($h, [IntPtr]::Zero, 40, 40, 700, 500, 0x14); Start-Sleep 1
$size = Gives "clear; stty size`r" '^\d+ \d+\|'; Check 'another size' ($size -match '^(\d+) (\d+)\|' -and $Matches[1] -gt 16 -and $Matches[2] -lt 80) $true
# Another tab is another terminal, in the same folder: WSL 1 would put it into the first.
$one = Gives "cd /usr/share; clear; tty`r" '^/dev/tty\d+\|'
[Desk]::Press(0x11, 0x10, 0x54); Start-Sleep 3
$two = Gives "clear; tty`r" '^/dev/tty\d+\|'; Check 'a new tab' ("$one $two" -match '^(/dev/tty\d+)\|/usr/share#  (/dev/tty\d+)\|/usr/share# $' -and $Matches[1] -ne $Matches[2]) $true
[void](Gives "vi /etc/passwd`r" 'passwd 1/'); Check 'a program that fills the screen' (Face) 'idle'
Does 'Close'; Check 'closing asks' "$((Named 'Close the window?') -ne $null) $((Named "$name is still running.") -ne $null)" 'True True'
$s = [Diagnostics.Stopwatch]::StartNew(); [Desk]::Press(0x0D); Check 'and closes soon' "$($p.WaitForExit(10000) -and $s.ElapsedMilliseconds -lt 4000) $($p.ExitCode)" 'True 0'
Open "--wsl $name"; [void](Gives '' '# $'); Does 'Close'; Check 'at the prompt it does not ask' "$($p.WaitForExit(4000)) $($p.ExitCode)" 'True 0'
foreach ($i in 1..50) { $left = @(Get-Process wsl, bash, vi -ErrorAction SilentlyContinue); if (-not $left) { break }; Start-Sleep -Milliseconds 200 }
Check 'nothing is left' ($left.Name -join ', ') ''
# One that is not there: iytty says so, where wsl would be gone with what it said.
$p = Start-Process $Exe -ArgumentList '--wsl nowhere' -PassThru; $h = [IntPtr]::Zero
foreach ($i in 1..50) { $h = [Desk]::Find($p.Id, '#32770'); if ($h -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }
Check 'one that is not there' ($h -ne [IntPtr]::Zero -and $null -ne [Windows.Automation.AutomationElement]::FromHandle($h).FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), 'there is no WSL distribution "nowhere"'))) $true
Stop-Process -Id $p.Id -Force; wsl.exe --unregister $name | Out-Null
"$script:bad failed"; exit $script:bad
