. "$PSScriptRoot\lib.ps1"
$u8 = New-Object Text.UTF8Encoding $false
$base = "shell = cmd.exe /k prompt `$g`r`nupdates = off`r`n# $([char]0x131)$([char]0x15F)$([char]0x131)k`r`nbackground = #800000`r`n"
$encs = @{ bom = (New-Object Text.UTF8Encoding $true); le = [Text.Encoding]::Unicode; be = [Text.Encoding]::BigEndianUnicode; ansi = [Text.Encoding]::GetEncoding(1254) }
foreach ($k in 'bom', 'le', 'be', 'ansi') {
  $at = NewData "enc$k" ''; [IO.File]::WriteAllText("$at\iytty\settings.txt", $base, $encs[$k])
  $p, $h = Start-It @('cmd /k prompt $g'); Say "== $k : background $(Pixel $h 300 300)"; Pic $h "enc-$k"
  # the settings screen: into the first page, change the theme once
  [D]::Press($ctrl, 0xBC); Start-Sleep 1; Pic $h "page-$k"; [D]::Press($right); [D]::Press($right); Start-Sleep 1; Pic $h "page-$k-changed"
  Say "   after a change: $([IO.File]::ReadAllBytes("$at\iytty\settings.txt")[0..5] -join ' ') ..."; Say ([IO.File]::ReadAllText("$at\iytty\settings.txt", $encs[$k]))
  [D]::Press($ctrl, 0x5A); Start-Sleep 1; $now = [IO.File]::ReadAllText("$at\iytty\settings.txt", $encs[$k]); Say "   undone, same as before: $($now -ceq $base)"
  Alive $p $at $k; Stop-It $p
}
# wrong values: what is said
$at = NewData wrong "$usual`ntheme = Nord`nfont-size = 11,5`nfont-size = nan`nbackground = red`nkey-copy = ctrl+foo`nheart-idle = abc`nbackground-opacity = 2`n= 5`nfont = NoSuchFont`n"
$p, $h = Start-It @(); Pic $h wrong; [D]::Press($ctrl, 0xBC); Start-Sleep 1; Pic $h wrong-page; Alive $p $at wrong; Stop-It $p
# the file changes while it runs; then goes away; then is half-written
$at = NewData live $usual
$p, $h = Start-It @(); $a = Pixel $h 300 300
Add-Content "$at\iytty\settings.txt" "background = #800000"; Start-Sleep 2; $b = Pixel $h 300 300
Remove-Item "$at\iytty\settings.txt"; Start-Sleep 2; $c = Pixel $h 300 300
[IO.File]::WriteAllText("$at\iytty\new.txt", "${usual}background = #008000`n", $u8); Move-Item "$at\iytty\new.txt" "$at\iytty\settings.txt"; Start-Sleep 2; $d = Pixel $h 300 300
Remove-Item "$at\iytty" -Recurse -Force; Start-Sleep 2; New-Item -ItemType Directory "$at\iytty" | Out-Null; [IO.File]::WriteAllText("$at\iytty\settings.txt", "background = #000080`n", $u8); Start-Sleep 3; $e = Pixel $h 300 300
Say "== live: start $a, added $b, deleted $c, moved over $d, folder removed and made anew $e (want #000080)"
Alive $p $at live; Stop-It $p
# a theme of one's own, edited while chosen
$at = NewData theme "${usual}theme = mine`n"; New-Item -ItemType Directory "$at\iytty\themes" | Out-Null; [IO.File]::WriteAllText("$at\iytty\themes\mine.txt", "background = #800000`n", $u8)
$p, $h = Start-It @(); $a = Pixel $h 300 300; [IO.File]::WriteAllText("$at\iytty\themes\mine.txt", "background = #008000`n", $u8); Start-Sleep 2; Say "== own theme: $a then $(Pixel $h 300 300)"
# a key changed on the screen: go through the pages to Keys, take the first
[D]::Press($ctrl, 0xBC); Start-Sleep 1; foreach ($i in 1..15) { [D]::Press($down) }; Pic $h keys-list; [D]::Press($right); [D]::Press($enter); [D]::Press($ctrl, $shift, 0x59); Start-Sleep 1; Pic $h keys-set; Say (Get-Content "$at\iytty\settings.txt")
# reset by Del, and close by Esc
[D]::Press(0x2E); Start-Sleep 1; Say "-- after Del:"; Say (Get-Content "$at\iytty\settings.txt"); [D]::Press($esc); [D]::Press($esc); Start-Sleep 1; Pic $h keys-closed; Alive $p $at keys; Stop-It $p
