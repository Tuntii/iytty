# iytty puts a new one in its place: from a server here with good and bad releases, and once it
# asks GitHub itself. It opens windows: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.IO; using System.Runtime.InteropServices; using System.Threading;
public static class Win {
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  // How often there was nothing at that path, of so many looks, until Stop.
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] static extern uint GetFileAttributesW(string p);
  static volatile bool stop; static Thread looks; public static long Looks, Missing;
  public static void Watch(string p) { stop = false; Looks = Missing = 0; looks = new Thread(() => { while (!stop) { Looks++; if (GetFileAttributesW(p) == 0xFFFFFFFF) Missing++; } }); looks.Start(); }
  public static void Stop() { stop = true; looks.Join(); }
  // Has a file open as a virus scanner does, others may only read it: from when it is there on.
  public static Thread Hold(string p, int ms) { var t = new Thread(() => { for (int i = 0; i < 20000; i++) { try { using (new FileStream(p, FileMode.Open, FileAccess.Read, FileShare.Read)) Thread.Sleep(ms); return; } catch (IOException) { Thread.Sleep(1); } catch (UnauthorizedAccessException) { Thread.Sleep(1); } } }); t.Start(); return t; }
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

# As GitHub does it, the files are at another address. `cut`: it hangs up in the middle, `busy`: it
# had too many questions, `tag`: the version it says is the newest.
@'
const fs = require("fs"), [, , web, log] = process.argv;
require("http").createServer((q, a) => {
  fs.appendFileSync(log, q.url + "\n");
  const name = q.url.split("/").pop();
  const is = (f) => fs.existsSync(web + "/" + f), busy = () => a.writeHead(429, { "retry-after": "60" }).end("Too many requests");
  if (is("busy")) return busy();
  if (name === "latest") return a.writeHead(302, { location: "http://127.0.0.1:8123/releases/tag/v" + (is("tag") ? fs.readFileSync(web + "/tag", "latin1").trim() : "2.0.0") }).end();
  if (is("busy-files")) return busy();
  if (q.url.includes("/download/")) return a.writeHead(302, { location: "/files/" + name }).end();
  if (!fs.existsSync(web + "/" + name)) return a.writeHead(404).end("Not Found");
  const all = fs.readFileSync(web + "/" + name);
  a.writeHead(200, { "content-length": all.length });
  if (name === "iytty.exe" && fs.existsSync(web + "/cut")) return a.write(all.subarray(0, all.length >> 1), () => setTimeout(() => a.destroy(), 200));
  a.end(all);
}).listen(8123, "127.0.0.1");
'@ | Out-File -Encoding ascii "$at\server.js"

# Windows may hold a program's file for a moment after its end.
function Fresh {
  foreach ($i in 1..50) {
    Remove-Item "$in\*", $said, $log -Force -ErrorAction SilentlyContinue
    try { if (-not (Get-ChildItem $in)) { Copy-Item "$at\one.exe" $mine; return } } catch { if ($i -eq 50) { throw } }
    Start-Sleep -Milliseconds 200
  }
  throw "$in is not empty: $(Files)"
}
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
  Fresh; "no program$('2.0.0'.PadRight(24))" | Out-File -Encoding ascii "$at\none.txt"; Release "$at\none.txt"
  $script:went = Update; Same 'no program' 4 'iytty 2.0.0 is out, but Windows does not run it'

  Release "$at\two.exe"; Fresh
  icacls $in /deny '*S-1-1-0:(WD,AD)' | Out-Null
  $script:went = Update; Same 'a folder of others' 3 'iytty 2.0.0 is out, but iytty cannot change its own file here: github.com/Tuntii/iytty/releases'
  icacls $in /remove:d '*S-1-1-0' | Out-Null

  # Windows that are not to ask: a build without a version, `updates = off`, and one after a look
  # today. Each has its own folder and settings.
  Fresh; $three = foreach ($k in 'dev', 'off', 'today') {
    $d = "$at\$k"; New-Item -ItemType Directory -Force "$d\iytty" | Out-Null; Remove-Item "$d\iytty\*"
    Copy-Item $(if ($k -eq 'dev') { "$at\local.exe" } else { "$at\one.exe" }) "$d\iytty.exe" -Force
    if ($k -eq 'off') { 'updates = off' | Out-File -Encoding ascii "$d\iytty\settings.txt" }
    if ($k -eq 'today') { 'today' | Out-File -Encoding ascii "$d\iytty\update.txt" }
    $env:APPDATA = $d; $q = Start-Process "$d\iytty.exe" -ArgumentList 'cmd.exe' -WorkingDirectory $at -PassThru; $held = $q.Handle; $q }
  $env:APPDATA = $at; Start-Sleep 15
  Check 'a build without a version, updates = off and a second look on one day ask nobody' "$(Asked) $((Get-ChildItem "$at\*\iytty\update.txt").Count) $((Get-Content "$at\today\iytty\update.txt"))" '0 1 today'
  $three | ForEach-Object { $_.Kill(); $_.WaitForExit() }

  # The window itself, a day later.
  Fresh; "confirm-close = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"; 'today' | Out-File -Encoding ascii $said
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

  # GitHub has had too many questions, for the version or for the files: that is no look.
  Fresh; Release "$at\two.exe"; 'x' | Out-File "$web\busy"
  $script:went = Update; Same 'too many questions' 1 'nothing'
  Fresh; Remove-Item "$web\busy"; 'x' | Out-File "$web\busy-files"
  $script:went = Update; Same 'too many downloads' 1 'nothing'
  # Never an older one, neither by its name nor by what is in it.
  Fresh; Release "$at\two.exe"; '0.9.0' | Out-File -Encoding ascii "$web\tag"
  $script:went = Update; Same 'an older release' 0 'iytty 1.0.0 is the newest'; Check 'an older release is not downloaded' (Asked) 1
  Fresh; Release "$at\one.exe"
  $script:went = Update; Same 'an older program in a newer release' 4 'iytty 2.0.0 is out, but another version came'

  Release "$at\two.exe"
  Fresh; Stamped "$at\local.exe" 2.0.0-beta.1 $mine; Remove-Item "$mine.sha256"
  Check 'a beta goes to its release' "$(Update) $(Version $mine) $(Files)" '2 2.0.0 iytty.exe iytty.exe.2.0.0-beta.1.old'

  # Another program has a file open.
  foreach ($f in "$mine.new", $mine) {
    Fresh; $t = [Win]::Hold($f, 3000); Start-Sleep -Milliseconds 100
    Check "$(Split-Path $f -Leaf) is held for 3 s" "$(Update) $(Version $mine) $(Files)" '2 2.0.0 iytty.exe iytty.exe.1.0.0.old'; $t.Join() }
  Fresh; $t = [Win]::Hold($mine, 32000); Start-Sleep -Milliseconds 100
  Check 'iytty.exe is held for long' "$(Update) $(Said), $(Version $mine)" '4 iytty 2.0.0 is out, but another program has iytty.exe open, 1.0.0'; $t.Join()
  # What an earlier update left, and cannot go now.
  Fresh; Copy-Item $mine "$mine.1.0.0.old"; $t = [Win]::Hold("$mine.1.0.0.old", 3000); Start-Sleep -Milliseconds 100
  Check 'an old name that cannot go' "$(Update) $(Version $mine) $((Get-ChildItem $in).Count) $(Test-Path "$mine.1.0.0-1.old")" '2 2.0.0 3 True'; $t.Join()

  # Two at once: by hand, and two windows. One does it.
  Fresh; $two = foreach ($i in 1, 2) { $q = Start-Process $mine -ArgumentList '--update' -PassThru; $held = $q.Handle; $q }
  $two | ForEach-Object { [void]$_.WaitForExit(60000) }; $codes = ($two | ForEach-Object ExitCode | Sort-Object -Descending) -join ' '
  Check 'two at once' "$($codes -in '2 1', '2 0') $(Version $mine) $(Files)" 'True 2.0.0 iytty.exe iytty.exe.1.0.0.old'
  Fresh; $two = foreach ($i in 1, 2) { $q = Start-Process $mine -ArgumentList 'cmd.exe' -PassThru; $held = $q.Handle; $q }
  foreach ($i in 1..60) { Start-Sleep 1; if ((Said) -like '*2.0.0*') { break } }; Start-Sleep 2
  Check 'two windows at once' "$(Said), $(Version $mine) $(Files), $(@($two | Where-Object { -not $_.HasExited }).Count) open" 'iytty 2.0.0 is here: the next window you open is the new one, 2.0.0 iytty.exe iytty.exe.1.0.0.old, 2 open'
  $two | ForEach-Object { $_.Kill(); $_.WaitForExit() }

  # Stopped at any moment, as when the power goes: there is always an iytty.exe, and a whole one.
  Fresh; Update | Out-Null; [Win]::Watch($mine); $kinds = @{}
  $whole = @{ (Get-FileHash "$at\one.exe").Hash = 'old'; (Get-FileHash "$at\two.exe").Hash = 'new' }
  foreach ($i in 0..39) {
    [IO.File]::Copy("$at\one.exe", $mine, $true); $q = Start-Process $mine -ArgumentList '--update' -PassThru; $held = $q.Handle
    # One that ends just now cannot be stopped any more.
    if (-not $q.WaitForExit(5 * $i)) { try { $q.Kill() } catch { }; if (-not $q.WaitForExit(60000)) { throw 'it does not stop' } }
    $k = $whole[(Get-FileHash $mine).Hash]; $kinds["$k"]++ }
  [Win]::Stop(); "     after $($kinds['old']) stops the old one, after $($kinds['new']) the new one; $([Win]::Looks) looks"
  Check 'stopped at any moment' "$($kinds['']) $([Win]::Missing)" ' 0'
  [IO.File]::Copy("$at\one.exe", $mine, $true); Check 'and the next look does it' "$(Update) $(Version $mine) $(Files)" '2 2.0.0 iytty.exe iytty.exe.1.0.0.old'

  # A folder that is an administrator's, without and with that right.
  $home_ = $in, $mine; $in = "$env:ProgramFiles\iytty_update"; $mine = "$in\iytty.exe"; New-Item -ItemType Directory -Force $in | Out-Null; Fresh
  $word = ConvertTo-SecureString "Aa1!$([guid]::NewGuid())" -AsPlainText -Force; New-LocalUser iytty_try -Password $word | Out-Null; Add-LocalGroupMember -SID S-1-5-32-545 -Member iytty_try
  try {
    Start-Process $mine -ArgumentList '--update' -WorkingDirectory $in -Credential (New-Object Management.Automation.PSCredential 'iytty_try', $word)
    foreach ($i in 1..60) { Start-Sleep -Milliseconds 500; $theirs = Get-Item 'C:\Users\iytty_try*\AppData\Roaming\iytty\update.txt' -ErrorAction SilentlyContinue; if ($theirs) { Start-Sleep 1; Copy-Item $theirs $said; break } }
  } finally { Remove-LocalUser iytty_try }
  Check 'Program Files, not as administrator' "$(Said), $(Version $mine) $(Files)" 'iytty 2.0.0 is out, but iytty cannot change its own file here: github.com/Tuntii/iytty/releases, 1.0.0 iytty.exe'
  Fresh; Check 'Program Files, as administrator' "$(Update) $(Version $mine) $(Files)" '2 2.0.0 iytty.exe iytty.exe.1.0.0.old'
  Remove-Item $in -Recurse -Force

  # A disk without second names for files, first with room and then full.
  $disk = "$at\disk.vhd"; "create vdisk file=`"$disk`" maximum=64`nselect vdisk file=`"$disk`"`nattach vdisk`ncreate partition primary`nformat fs=exfat quick`nassign letter=V" | diskpart | Out-Null
  try {
    $in = 'V:\in'; $mine = "$in\iytty.exe"; New-Item -ItemType Directory $in | Out-Null; Fresh
    Check 'exFAT' "$(Update) $(Version $mine) $(Files)" '2 2.0.0 iytty.exe iytty.exe.1.0.0.old'
    Fresh; fsutil file createnew V:\full ((Get-PSDrive V).Free - 1MB) | Out-Null
    $script:went = Update; Same 'a full disk' 4 'iytty 2.0.0 is out, but there is no room for it'
  } finally { "select vdisk file=`"$disk`"`ndetach vdisk" | diskpart | Out-Null; $in, $mine = $home_ }
} finally { if (-not $server.HasExited) { $server.Kill() } }

# GitHub's own answer. Nothing is newer than this version.
Fresh; Stamped $Exe 9999.0.0 $mine; Remove-Item "$mine.sha256"
Check 'GitHub says which is the newest' "$(Update) $(Said)" '0 iytty 9999.0.0 is the newest'
if ($script:bad) { "$($script:bad) failed"; exit 1 }
