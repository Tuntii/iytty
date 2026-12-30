. "$PSScriptRoot\lib.ps1"
$at = NewData cli
foreach ($a in '--version', '--help', '-h', '--Version', '--version x', '--wsl', 'nosuchprogram', '"C:\no such\x.exe"') {
  $p = Start-Process $exe -ArgumentList $a -PassThru -RedirectStandardOutput "$pics\out.txt" -RedirectStandardError "$pics\err.txt"; $null = $p.Handle
  Start-Sleep 3
  $w = [D]::Windows($p.Id)
  Say "== $a : exited=$($p.HasExited) code=$(if($p.HasExited){$p.ExitCode}) out=$(Get-Content "$pics\out.txt" -Raw) err=$(Get-Content "$pics\err.txt" -Raw) windows=$($w -join ' ; ')"
  foreach ($x in $w) { $h = [IntPtr][long]($x.Split('|')[0]); $n = $x.Split('|')[1]; $all = [Windows.Automation.AutomationElement]::FromHandle($h).FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition); if ($n -eq 'iytty') { Say (Txt $h) } else { foreach ($e in $all) { Say "   $($e.Current.Name)" } } }
  Say "   folder: $((Get-ChildItem $at -Recurse | % Name) -join ', ')"
  Stop-It $p
}
# a folder with blanks and Turkish letters, for the program and for what it runs
$tr = "Bir klas$([char]0xF6)r $([char]0x131)$([char]0x15F)$([char]0x131)k $([char]0x130)$([char]0x11F)"
$dir = "$env:TEMP\$tr"; New-Item -ItemType Directory -Force $dir | Out-Null; Copy-Item $exe "$dir\iytty.exe"
"@echo off`r`necho args: %*`r`ncd`r`n" | Out-File -Encoding ascii "$dir\a b.cmd"
$at = NewData tr "updates = off`n"
$p, $h = Start-It @() "$dir\iytty.exe" $dir; Start-Sleep 3; Say "== in $tr, powershell:"; Say (Txt $h); Pic $h tr; Say ([D]::Windows($p.Id)); Stop-It $p
$p, $h = Start-It @("cmd /k `"a b.cmd`" one `"two three`"") "$dir\iytty.exe" $dir; Say "== cmd /k in it:"; Say (Txt $h); Stop-It $p
$p, $h = Start-It @(".\a b.cmd") "$dir\iytty.exe" $dir; Say "== .\a b.cmd unquoted-by-shell:"; Say ([D]::Windows($p.Id)); Stop-It $p
$p, $h = Start-It @("`".\a b.cmd`" x") "$dir\iytty.exe" $dir; Say "== quoted .\a b.cmd:"; Say ([D]::Windows($p.Id)); if ($h -ne [IntPtr]::Zero) { Say (Txt $h) }; Stop-It $p
# first start ever, updates as they come; then a second window; then the file is written by hand
$at = NewData first
$p, $h = Start-It @('cmd /k')
Start-Sleep 8; Say "== first start, after 9 s: $((Get-ChildItem $at -Recurse | % { $_.FullName.Substring($at.Length) }) -join ', ')"; Pic $h first
if (Test-Path "$at\iytty\update.txt") { Say (Get-Content "$at\iytty\update.txt") }
Stop-It $p
$at = NewData hand
$p, $h = Start-It @('cmd /k')
$before = Pixel $h 300 300
New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; "background = #800000`nupdates = off" | Out-File -Encoding ascii "$at\iytty\settings.txt"
Start-Sleep 3; Say "== file written by hand on a first start: $before -> $(Pixel $h 300 300) (want #800000)"
"background = #008000`nupdates = off" | Out-File -Encoding ascii "$at\iytty\settings.txt"; Start-Sleep 3; Say "   saved again: $(Pixel $h 300 300) (want #008000)"
Stop-It $p
# two windows from nothing, Ctrl+, in one
$at = NewData two
$p, $h = Start-It @('cmd /k'); $q, $g = Start-It @('cmd /k')
[void][D]::SetForegroundWindow($h); Start-Sleep 1; [D]::Press($ctrl, 0xBC); [D]::Press($ctrl, 0xBC); Start-Sleep 3
Say "== two windows, settings made by Ctrl+, : $((Get-ChildItem $at -Recurse | % Name) -join ', ')"
$before = Pixel $g 300 300; Add-Content "$at\iytty\settings.txt" "`nbackground = #800000"; Start-Sleep 3
Say "   the other window: $before -> $(Pixel $g 300 300) (want #800000)"
Stop-It $p; Stop-It $q; Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process
