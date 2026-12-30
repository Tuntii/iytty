. "$PSScriptRoot\lib.ps1"
$u8 = New-Object Text.UTF8Encoding $false
$base = "shell = cmd.exe /k prompt `$g`r`nupdates = off`r`n# $([char]0x131)$([char]0x15F)$([char]0x131)k`r`nbackground = #800000`r`n"
$encs = @{ bom = (New-Object Text.UTF8Encoding $true); le = [Text.Encoding]::Unicode; be = [Text.Encoding]::BigEndianUnicode; ansi = [Text.Encoding]::GetEncoding(1254) }
foreach ($k in 'bom', 'le', 'be', 'ansi') {
  $at = NewData "enc$k" ''; [IO.File]::WriteAllText("$at\iytty\settings.txt", $base, $encs[$k])
  $p, $h = Start-It @('cmd /k prompt $g'); Say "== $k : background $(Pixel $h 300 300)"; Pic $h "enc-$k"
  # the settings screen: into the first page, change the theme once
  [D]::Press($ctrl, 0xBC); Start-Sleep 1; Pic $h "page-$k"; [D]::Press($right); [D]::Press($right); [D]::Press($enter); Start-Sleep 1; Pic $h "page-$k-changed"
  Say "   after a change: $([IO.File]::ReadAllBytes("$at\iytty\settings.txt")[0..5] -join ' ') ..."; Say ([IO.File]::ReadAllText("$at\iytty\settings.txt", $encs[$k]))
  [D]::Press($ctrl, 0x5A); Start-Sleep 1; $now = [IO.File]::ReadAllText("$at\iytty\settings.txt", $encs[$k]); Say "   undone, same as before: $($now -ceq $base)"
  Alive $p $at $k; Stop-It $p
}
# the background follows the theme when the file has no colour of its own
foreach ($k in 'bom', 'le', 'ansi') {
  $at = NewData "th$k" ''; [IO.File]::WriteAllText("$at\iytty\settings.txt", "shell = cmd.exe /k prompt `$g`r`nupdates = off`r`n# $([char]0x131)$([char]0x15F)`r`n", $encs[$k])
  $p, $h = Start-It @(); [D]::Press($ctrl, 0xBC); Start-Sleep 1; [D]::Press($right); [D]::Press($right); [D]::Press($enter); Start-Sleep 1; Say "== $k theme: $([IO.File]::ReadAllText("$at\iytty\settings.txt", $encs[$k]))"; Stop-It $p
  $p, $h = Start-It @(); Say "after a restart: $(Pixel $h 300 300)"; Stop-It $p
}
