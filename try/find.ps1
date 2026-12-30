. "$PSScriptRoot\lib.ps1"
$at = NewData find $usual
function T($s) { $s -creplace '\{i\}', [char]0x131 -creplace '\{I\}', [char]0x130 -creplace '\{s\}', [char]0x15F -creplace '\{S\}', [char]0x15E }
$lines = @((T 'I{S}IK one'), (T '{i}{s}{i}k two'), (T '{I}STANBUL three'), 'ISTANBUL four', 'istanbul five', 'sik six', (T 's{i}k seven'), ('x' * 110 + 'WRAPPEDWORD' + 'y' * 20), "emoji $([char]::ConvertFromUtf32(0x1F389))party end", "$([char]0x6F22)$([char]0x5B57) wide end") + (1..80 | % { "filler $_" })
[IO.File]::WriteAllLines("$at\t.txt", [string[]]$lines, (New-Object Text.UTF8Encoding $false))
$p, $h = Start-It @() $exe $at
function Size($w, $t) { [void][D]::SetWindowPos($h, [IntPtr]::Zero, 20, 20, $w, $t, 0x14); Start-Sleep -Milliseconds 700 }
[D]::Type($h, "chcp 65001 >nul & cls & type `"$at\t.txt`"`r"); Start-Sleep 1
function Open { [D]::Press($ctrl, $shift, 0x46) }
function Look($s, $n = 1) { Open; [D]::Type($h, $s); Start-Sleep -Milliseconds 400; Say "== '$s': $(Sel $h)"; foreach ($i in 2..$n) { if ($n -gt 1) { [D]::Press($enter); Say "   next: $(Sel $h)" } }; [D]::Press($esc) }
function Clear-Box { }
Look (T '{i}{s}{i}k') 3; [D]::Type($h, "`b")
foreach ($w in 'istanbul', (T 's{i}k'), 'sik', (T '{i}{s}{i}k'), (T "$([char]0x5B57) wide"), 'wide end', (T "$([char]0x6F22)$([char]0x5B57)"), "$([char]0x5B57)", "$([char]::ConvertFromUtf32(0x1F389))party", "$([char]::ConvertFromUtf32(0x1F389))") { Look $w 4 }
Open; [D]::Type($h, 'filler'); foreach ($i in 1..3) { [D]::Press($enter) }; Say "4th filler: $(Sel $h)"; Size 700 600; Say "after resize: $(Sel $h)"; [D]::Press($enter); Say "enter: $(Sel $h)"; [D]::Press($esc); Size 900 600
# resize with the box open
Open; [D]::Type($h, 'wrappedword'); Start-Sleep -Milliseconds 400; Pic $h found
foreach ($w in 500, 1200, 250, 900) { Size $w 600; Say "resized $w : $(Sel $h)"; [D]::Press($enter); Say "   enter: $(Sel $h)" }; Pic $h after-resize; [D]::Press($esc)
# open, resize, then type more: does it still find the newest first
Size 900 600; [D]::Type($h, "cls`r"); [D]::Type($h, "type `"$at\t.txt`"`r"); Start-Sleep 1; Open; Size 300 600; [D]::Type($h, 'filler'); Start-Sleep -Milliseconds 500; Say "opened, narrowed, typed filler (newest is filler 80): $(Sel $h)"; [D]::Press($esc); Size 900 600
# zoom with the box open
Open; [D]::Type($h, 'filler 7'); [D]::Press($ctrl, 0xBB); [D]::Press($ctrl, 0xBB); Start-Sleep 1; Pic $h zoomed; Say "zoomed: $(Sel $h)"; [D]::Press($ctrl, 0x30); [D]::Press($esc)
# output running
[D]::Type($h, "for /l %i in (1,1,3000) do @echo run %i & @ping -n 1 127.0.0.1 >nul`r"); Start-Sleep 2; Open; [D]::Type($h, 'istanbul'); Start-Sleep 1; Say "while running: $(Sel $h)"; [D]::Press($enter); Start-Sleep 1; Say "   enter: $(Sel $h)"; Pic $h running; [D]::Press($down); Say "   down: $(Sel $h)"; [D]::Press($esc); [D]::Press($ctrl, 0x43); Start-Sleep 2
# other pane, other tab
Open; [D]::Type($h, 'run'); [D]::Press($alt, $shift, 0x44); Start-Sleep 1; Pic $h split-while-open; [D]::Type($h, "echo typed into the new pane`r"); Say "new pane: $(Txt $h 1)"; [D]::Press($alt, $left); Say "old pane selection: $(Sel $h 0)"
Open; [D]::Type($h, 'run'); [D]::Press($ctrl, $shift, 0x54); Start-Sleep 1; [D]::Type($h, "echo typed into the new tab`r"); Say "new tab: $(Txt $h)"
# a screen with nothing found, alternate screen, and a huge needle
Open; [D]::Type($h, 'zzzz'); Start-Sleep -Milliseconds 500; Pic $h none; [D]::Type($h, 'q' * 300); Start-Sleep 1; Pic $h long; foreach ($i in 1..5) { [D]::Press(8) }; [D]::Press($enter); [D]::Press($up); [D]::Press($down); Size 120 100; Pic $h tiny; Size 900 600; [D]::Press($esc)
Alive $p $at end; Stop-It $p
