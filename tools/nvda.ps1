# Has NVDA, a screen reader, read iytty, without sound, and looks at what it says: what programs
# write, what is typed, and never a password. It takes the keyboard: not for a PC that somebody
# works at.
param([string]$Exe = "$PWD\iytty.exe", [string]$Name = 'NVDA')
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$at = "$env:TEMP\iytty_nvda"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
if (-not (Test-Path "$at\nvda\nvda.exe")) {
  Invoke-WebRequest -UseBasicParsing 'https://github.com/nvaccess/nvda/releases/download/release-2026.3.3/nvda_2026.3.3.exe' -OutFile "$at\setup.exe"
  if ((Get-FileHash "$at\setup.exe").Hash -ne '30825468ff67afa161c7be0ba28560faa5a93a16a99f7e374a0f966612aeeb8e') { throw 'not the NVDA that was meant' }
  Start-Process "$at\setup.exe" -ArgumentList "--create-portable-silent --portable-path=$at\nvda" -Wait
}
New-Item -ItemType Directory -Force "$at\settings" | Out-Null
# Each letter and each word that is typed is said, wherever.
"schemaVersion = 25`n[general]`n`tshowWelcomeDialogAtStartup = False`n`tplayStartAndExitSounds = False`n[update]`n`tautoCheck = False`n`taskedAllowUsageStats = True`n[speech]`n`tsynth = silence`n[keyboard]`n`tspeakTypedCharacters = 2`n`tspeakTypedWords = 2`n" | Out-File -Encoding ascii "$at\settings\nvda.ini"
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Hand {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern short VkKeyScanW(char c);
  [DllImport("user32.dll")] static extern uint MapVirtualKeyW(uint k, uint how);
  public static IntPtr Find(int pid) { IntPtr h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) return h; } return h; }
  static void Key(int k, uint f) { keybd_event((byte)k, (byte)MapVirtualKeyW((uint)k, 0), f, UIntPtr.Zero); Thread.Sleep(15); }
  public static void Press(params int[] keys) { foreach (int k in keys) Key(k, k == 0x2D || (k >= 0x25 && k <= 0x28) ? 1u : 0u); Array.Reverse(keys); foreach (int k in keys) Key(k, k == 0x2D || (k >= 0x25 && k <= 0x28) ? 3u : 2u); }
  // As a person does it, with keys.
  public static void Type(string s, int pause) { foreach (char c in s) { int v = VkKeyScanW(c); if ((v & 0x100) != 0) Press(0x10, v & 0xFF); else Press(v & 0xFF); Thread.Sleep(pause); } }
}
'@
$log = "$at\nvda.log"; Remove-Item $log -ErrorAction SilentlyContinue
"window-columns = 90`nwindow-rows = 20`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$was = $env:APPDATA; $env:APPDATA = $at
$p = Start-Process $Exe -ArgumentList 'cmd.exe /k "title Shell & prompt $g$s & cls"' -PassThru
$env:APPDATA = $was
$n = Start-Process "$at\nvda\nvda.exe" -ArgumentList "--config-path=$at\settings --log-file=$log --log-level=12 --disable-addons" -PassThru
foreach ($i in 1..100) { Start-Sleep -Milliseconds 200; $h = [Hand]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
function Log { $f = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite,Delete'); $s = (New-Object IO.StreamReader $f).ReadToEnd(); $f.Close(); $s }
foreach ($i in 1..150) { Start-Sleep -Milliseconds 400; if ((Test-Path $log) -and (Log) -match 'NVDA initialized') { break } }
Start-Sleep 3
$script:seen = 0
# What it said since the last time, as it was given to the voice.
function Said([int]$wait = 1500) {
  Start-Sleep -Milliseconds $wait
  $s = Log; $new = $s.Substring($script:seen); $script:seen = $s.Length
  $said = [regex]::Matches($new, "(?m)^Speaking \[(.*)\]\r?$") | ForEach-Object { [regex]::Matches($_.Groups[1].Value, "'((?:[^'\\]|\\.)*)'|`"((?:[^`"\\]|\\.)*)`"") | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Where-Object { $_ -and $_ -notmatch '^[a-z]{2}(_[A-Z]{2})?$' } }
  @($said) -join ' / '
}
$script:bad = 0
function Check([string]$what, [bool]$ok, [string]$heard) { if ($ok) { "ok   $what`: $heard" } else { $script:bad++; "FAIL $what`: $heard" } }
[void](Said 500)
# Away and back, so that it hears of the window.
Start-Process notepad.exe; Start-Sleep 3; [Hand]::Press(0x12); [void][Hand]::SetForegroundWindow($h)
$s = Said 3000; Check "$Name says where the user is" ($s -match 'terminal') $s
[Hand]::Type('echo', 200); $s = Said; Check 'the letters typed' ($s -match 'e.*c.*h.*o') $s
[Hand]::Type(' green apples', 60); [void](Said); [Hand]::Press(0x0D); $s = Said; Check 'what a program writes' ($s -match 'green apples') $s
[Hand]::Press(0x2D, 0x26); $s = Said; Check 'the line the cursor is in' ($s -match '>') $s
[Hand]::Type('dir C:\Windows\System32\drivers\etc', 20); [void](Said); [Hand]::Press(0x0D); $s = Said 2500; Check 'a listing' ($s -match 'hosts' -and $s -match 'services') $s
# Passwords: one that shows nothing, one that shows a star for each letter, and one whose line is
# taken away and written anew each time, as programs made with Node do.
function Secret([string]$what, [string]$command, [string]$ask) {
  [Hand]::Type($command, 15); [void](Said); [Hand]::Press(0x0D); $s = Said 3500; Check "$what asks" ($s -match $ask) $s
  [Hand]::Type('kx7qz', 250); $s = Said; $one = $s
  [Hand]::Press(0x0D); $s = Said 3000
  Check "$what`: no letter of it is said" (-not ("/ $one / $s /" -cmatch '/ [kx7qz] /|kx|7q|qz')) "$one // $s"
}
Secret 'a password that is not shown' 'runas /user:nobody cmd' 'password'
# As programs made with Go and Rust read one.
@'
Add-Type -Namespace W -Name C -MemberDefinition '[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n); [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);'
$k = [W.C]::GetStdHandle(-10); [Console]::Write('Key: '); [void][W.C]::SetConsoleMode($k, 3); [void][Console]::ReadLine(); [void][W.C]::SetConsoleMode($k, 7)
'@ | Out-File -Encoding ascii "$at\hidden.ps1"
Secret 'a line that is not shown' "powershell -NoProfile -ExecutionPolicy Bypass -File $at\hidden.ps1" 'Key'
Secret 'a password as stars' 'powershell -NoProfile -Command Read-Host -AsSecureString Word' 'Word'
'$n = 0; [Console]::Write("Token: "); while (($k = [Console]::ReadKey($true)).KeyChar -ne 13) { $n++; [Console]::Write("`r" + " " * 30 + "`r"); [Threading.Thread]::Sleep(3); [Console]::Write("Token: "); [Console]::Write("*" * $n) }; [Console]::WriteLine()' | Out-File -Encoding ascii "$at\anew.ps1"
Secret 'a password that is drawn anew' "powershell -NoProfile -ExecutionPolicy Bypass -File $at\anew.ps1" 'Token'
# The rest of the window.
[Hand]::Press(0x11, 0x10, 0x46); $s = Said; Check 'the search box' ($s -match 'Find' -and $s -match 'edit') $s
[Hand]::Type('apples', 60); $s = Said; Check 'the line that was found' ($s -match 'green apples') $s
[Hand]::Press(0x1B); $s = Said; Check 'back in the text' ($s -match 'terminal') $s
[Hand]::Press(0x11, 0x10, 0x54); $s = Said 2500; Check 'another tab' ($s -match 'terminal') $s
[Hand]::Type('ping -n 60 127.0.0.1', 20); [Hand]::Press(0x0D); [void](Said 2500)
[Hand]::Press(0x12, 0x73); $s = Said 2500; Check 'a question' ($s -match 'Close the window\?' -and $s -match 'ping is still running' -and $s -match 'button') $s
[Hand]::Press(0x09); $s = Said; Check 'its other button' ($s -match 'Cancel') $s
[Hand]::Press(0x1B); $s = Said; Check 'and back' ($s -match 'terminal') $s
# The settings.
[Hand]::Press(0x11, 0xBC); $s = Said 2500; Check 'the settings' ($s -match 'Colours' -and $s -match '1 of 9') $s
[Hand]::Press(0x28); $s = Said; Check 'the next page' ($s -match 'Text' -and $s -match '2 of 9') $s
[Hand]::Press(0x0D); [void](Said); [Hand]::Press(0x28); $s = Said; Check 'a number' ($s -match 'Size' -and $s -match 'spin') $s
[Hand]::Press(0x27); $s = Said; Check 'and what it is now' ($s -match '\.5') $s
[Hand]::Press(0x1B); [Hand]::Press(0x1B); [Hand]::Press(0x1B); $s = Said; Check 'back from the settings' ($s -match 'terminal') $s
$s = Log; $wrong = @([regex]::Matches($s, '(?m)^(ERROR|CRITICAL) - .*$') | ForEach-Object Value); "$($wrong.Count) errors in its log"; $wrong | Select-Object -First 10
if ($p.HasExited) { "FAIL iytty is gone: $($p.ExitCode)"; $script:bad++ } else { Stop-Process -Id $p.Id -Force }
Stop-Process -Id $n.Id -Force -ErrorAction SilentlyContinue; Get-Process nvda*, notepad -ErrorAction SilentlyContinue | Stop-Process -Force
if (Test-Path out) { Copy-Item $log "out\nvda-$([IO.Path]::GetFileNameWithoutExtension($Exe)).log" }
"$script:bad failed"; exit $script:bad
