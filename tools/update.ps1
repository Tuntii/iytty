# iytty puts a new one in its place: from a server here with good and bad releases, and once it
# asks GitHub itself. It opens windows: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Win {
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
}
'@
$script:bad = 0
function Check($what, $got, $want) { if ("$got" -ceq "$want") { "ok   $what" } else { $script:bad++; "FAIL $what`n  got:  $got`n  want: $want" } }
$at = "$env:TEMP\iytty_update"; $web = "$at\web"; $in = "$at\in"
New-Item -ItemType Directory -Force "$at\iytty", $web, $in | Out-Null; $env:APPDATA = $at
$said = "$at\iytty\update.txt"; $mine = "$in\iytty.exe"; $log = "$at\log.txt"

# iytty with the address of the server here in the place of GitHub's.
$latin = [Text.Encoding]::GetEncoding(28591)
$from = 'https://github.com/Tuntii/iytty/releases/'; $here = 'http://127.0.0.1:8123/' + 'x' * 18 + '/'
$all = $latin.GetString([IO.File]::ReadAllBytes($Exe))
if ($here.Length -ne $from.Length -or -not $all.Contains($from)) { throw 'where is the address?' }
[IO.File]::WriteAllBytes("$at\local.exe", $latin.GetBytes($all.Replace($from, $here)))
function Stamped($what, $version, $to) { Copy-Item $what $to -Force; node "$PSScriptRoot\stamp.mjs" $to $version; if ($LASTEXITCODE) { throw 'no version' } }
Stamped "$at\local.exe" 1.0.0 "$at\one.exe"
Stamped "$at\local.exe" 2.0.0 "$at\two.exe"

# As GitHub does it, the files are at another address. `cut`: it hangs up in the middle.
@'
const fs = require("fs"), [, , web, log] = process.argv;
require("http").createServer((q, a) => {
  fs.appendFileSync(log, q.url + "\n");
  const name = q.url.split("/").pop();
  if (name === "latest") return a.writeHead(302, { location: "http://127.0.0.1:8123/releases/tag/v2.0.0" }).end();
  if (q.url.includes("/download/")) return a.writeHead(302, { location: "/files/" + name }).end();
  if (!fs.existsSync(web + "/" + name)) return a.writeHead(404).end("Not Found");
  const all = fs.readFileSync(web + "/" + name);
  a.writeHead(200, { "content-length": all.length });
  if (name === "iytty.exe" && fs.existsSync(web + "/cut")) return a.write(all.subarray(0, all.length >> 1), () => setTimeout(() => a.destroy(), 200));
  a.end(all);
}).listen(8123, "127.0.0.1");
'@ | Out-File -Encoding ascii "$at\server.js"

function Fresh { Remove-Item "$in\*", $said, $log -Force -ErrorAction SilentlyContinue; Copy-Item "$at\one.exe" $mine }
function Release($file) { Remove-Item "$web\*"; Copy-Item $file "$web\iytty.exe"; "$((Get-FileHash $file).Hash.ToLower())  iytty.exe`n" | Out-File -Encoding ascii "$web\iytty.exe.sha256" }
function Update { $p = Start-Process $mine -ArgumentList '--update' -PassThru; $held = $p.Handle; if (-not $p.WaitForExit(60000)) { $p.Kill(); throw 'it hangs' }; $p.ExitCode }
function Said { if (Test-Path $said) { (Get-Content $said -Raw).Trim() } else { 'nothing' } }
function Version($file) { (Get-Item $file).VersionInfo.ProductVersion }
function Files { (Get-ChildItem $in | Sort-Object Name | ForEach-Object Name) -join ' ' }
function Asked { if (Test-Path $log) { @(Get-Content $log).Count } else { 0 } }
function Open { $p = Start-Process $mine -ArgumentList 'cmd.exe /k "prompt $g"' -WorkingDirectory $at -PassThru; $held = $p.Handle; foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }; $p }
function Same($what, $code, $text) { Check "$what`: exit code" $script:went $code; Check "$what`: it says" (Said) $text; Check "$what`: the old one stays, alone" "$(Version $mine) $(Files)" '1.0.0 iytty.exe' }

Fresh
$script:went = Update; Same 'no connection' 1 'nothing'
$server = Start-Process node -ArgumentList "`"$at\server.js`" `"$web`" `"$log`"" -PassThru -WindowStyle Hidden; $held = $server.Handle
try {
  foreach ($i in 1..50) { try { (New-Object Net.Sockets.TcpClient '127.0.0.1', 8123).Close(); break } catch { Start-Sleep -Milliseconds 100 } }

  Fresh; Remove-Item "$web\*"
  $script:went = Update; Same 'a release without files' 4 'iytty 2.0.0 is out, but could not be downloaded'
  Fresh; Release "$at\two.exe"; 'x' | Out-File "$web\cut"
  $script:went = Update; Same 'half a download' 4 'iytty 2.0.0 is out, but the download was damaged'
  Fresh; Release "$at\two.exe"; Copy-Item "$at\one.exe" "$web\iytty.exe"
  $script:went = Update; Same 'another file' 4 'iytty 2.0.0 is out, but the download was damaged'
  Fresh; 'no program' | Out-File "$at\none.txt"; Release "$at\none.txt"
  $script:went = Update; Same 'no program' 4 'iytty 2.0.0 is out, but Windows does not run it'

  Release "$at\two.exe"; Fresh
  icacls $in /deny '*S-1-1-0:(WD,AD)' | Out-Null
  $script:went = Update; Same 'a folder of others' 3 'iytty 2.0.0 is out, but iytty cannot change its own file here: github.com/Tuntii/iytty/releases'
  icacls $in /remove:d '*S-1-1-0' | Out-Null

  # Windows that are not to ask.
  Fresh; Copy-Item "$at\local.exe" $mine -Force; $dev = Open
  Start-Sleep 13; Check 'a build without a version asks nobody' "$(Asked) $(Said)" '0 nothing'
  $dev.Kill(); $dev.WaitForExit()
  Fresh; 'updates = off' | Out-File -Encoding ascii "$at\iytty\settings.txt"; $off = Open
  Start-Sleep 13; Check 'updates = off asks nobody' "$(Asked) $(Said)" '0 nothing'
  $off.Kill(); $off.WaitForExit()
  Fresh; "confirm-close = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"; 'today' | Out-File -Encoding ascii $said; $day = Open
  Start-Sleep 13; Check 'a second look on one day does not happen' "$(Asked) $(Said)" '0 today'
  $day.Kill(); $day.WaitForExit()

  # The window itself, a day later.
  (Get-Item $said).LastWriteTime = (Get-Date).AddHours(-25)
  $w = Open; $h = $w.MainWindowHandle; [void][Win]::SetForegroundWindow($h)
  foreach ($i in 1..60) { Start-Sleep 1; if ((Said) -like '*2.0.0*') { break } }
  Check 'the window has it done' (Said) 'iytty 2.0.0 is here: the next window you open is the new one'
  Check 'the new one is in the place of the old one' "$(Version $mine) $(Files)" '2.0.0 iytty.exe iytty.exe.1.0.0.old'
  Start-Sleep 2
  $b = New-Object Drawing.Bitmap ([Windows.Forms.SystemInformation]::VirtualScreen.Width), ([Windows.Forms.SystemInformation]::VirtualScreen.Height)
  $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save("$at\told.png"); $g.Dispose(); $b.Dispose()
  [Win]::Type($h, "echo goes on> `"$at\on.txt`"`r"); Start-Sleep 1
  Check 'the open window goes on' "$($w.HasExited) $(if (Test-Path "$at\on.txt") { (Get-Content "$at\on.txt").Trim() })" 'False goes on'
  Check 'while it is open its file stays' "$(Update) $(Said) $(Files)" '0 iytty 2.0.0 is the newest iytty.exe iytty.exe.1.0.0.old'
  $w.Kill(); $w.WaitForExit()
  $new = Open; Check 'the next window opens' ($new.MainWindowHandle -ne [IntPtr]::Zero) 'True'; $new.Kill(); $new.WaitForExit()
  Check 'then it goes' "$(Update) $(Files)" '0 iytty.exe'
} finally { if (-not $server.HasExited) { $server.Kill() } }

# GitHub's own answer. Nothing is newer than this version.
Fresh; Stamped $Exe 9999.0.0 $mine; Remove-Item "$mine.sha256"
Check 'GitHub says which is the newest' "$(Update) $(Said)" '0 iytty 9999.0.0 is the newest'
if ($script:bad) { "$($script:bad) failed"; exit 1 }
