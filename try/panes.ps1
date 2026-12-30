. "$PSScriptRoot\lib.ps1"
function Size($w, $t) { [void][D]::SetWindowPos($h, [IntPtr]::Zero, 20, 20, $w, $t, 0x14); Start-Sleep -Milliseconds 500 }
$at = NewData panes $usual
$p, $h = Start-It @(); Size 900 600
[D]::Press($alt, $shift, 0xBB); [D]::Press($alt, $shift, 0xBD); [D]::Press($alt, $left); [D]::Press($alt, $shift, 0x44); Start-Sleep 1
Say "4 panes: shells $(Kids $p), terms $(@(Terms $h).Count)"; Pic $h four
foreach ($s in @(150,120), @(60,40), @(1,1), @(1000,700), @(300,700), @(1000,150), @(900,600)) { Size $s[0] $s[1]; Alive $p $at "size $s" }; Pic $h after-sizes
Say "after sizes: terms $(@(Terms $h).Count)"; foreach ($i in 0..3) { Say "- pane $i :"; Say (Txt $h $i) }
foreach ($i in 1..12) { [D]::Press($ctrl, 0xBB) }; Pic $h zoom-in; Alive $p $at zoomin; foreach ($i in 1..25) { [D]::Press($ctrl, 0xBD) }; Pic $h zoom-out; Alive $p $at zoomout; [D]::Press($ctrl, 0x30); Start-Sleep 1; Pic $h zoom-reset
foreach ($i in 1..20) { [D]::Press($alt, $shift, $left) }; foreach ($i in 1..20) { [D]::Press($alt, $shift, $up) }; Pic $h pushed; Alive $p $at push
Size 80 60; [D]::Press($alt, $shift, 0x44); [D]::Press($alt, $shift, 0x44); Say "split in a tiny window: shells $(Kids $p)"; Size 900 600; Pic $h tiny-split; Say "terms $(@(Terms $h).Count)"
# tabs: three, type a mark in each, drag, close the middle
foreach ($i in 2..4) { [D]::Press($ctrl, $shift, 0x54); Start-Sleep -Milliseconds 700; [D]::Type($h, "title T$i`r") }; Pic $h tabs
$w = [Windows.Automation.AutomationElement]::FromHandle($h); Say "names: $(($w.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition) | % { $_.Current.Name }) -join ' | ')"
function Tabs { @([Windows.Automation.AutomationElement]::FromHandle($h).FindAll('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ControlTypeProperty), ([Windows.Automation.ControlType]::TabItem)))) }
$t = Tabs; $r = New-Object D+R; [void][D]::GetWindowRect($h, [ref]$r)
if ($t.Count -gt 2) {
  $a = $t[3].Current.BoundingRectangle; $b = $t[0].Current.BoundingRectangle
  $y = [int]($a.Y + $a.Height / 2 - $r.T); $x = [int]($a.X + 20 - $r.L)
  [void][D]::PostMessageW($h, 0x201, [IntPtr]1, [IntPtr]($y -shl 16 -bor $x))
  while ($x -gt 20) { $x -= 40; [void][D]::PostMessageW($h, 0x200, [IntPtr]1, [IntPtr]($y -shl 16 -bor ([Math]::Max($x, 1)))); Start-Sleep -Milliseconds 40 }
  [void][D]::PostMessageW($h, 0x202, [IntPtr]0, [IntPtr]($y -shl 16 -bor 5)); Start-Sleep 1
  Say "after drag: $((Tabs | % { $_.Current.Name }) -join ' | ')"; Pic $h dragged
}
# close questions in odd orders
[D]::Press($ctrl, $alt, 0x31); [D]::Type($h, "ping -n 600 127.0.0.1`r"); Start-Sleep 1
[D]::Press($ctrl, $shift, 0x57); Start-Sleep 1; Pic $h ask
[D]::Press($ctrl, $tab); Start-Sleep 1; Pic $h ask-tab; [D]::Press($ctrl, $shift, 0x46); [D]::Press($alt, $shift, 0x44); Pic $h ask-keys; [D]::Press($esc); Start-Sleep 1; Say "after esc: shells $(Kids $p), tabs $((Tabs).Count)"; Pic $h after-esc
[D]::Press($ctrl, $shift, 0x57); [void][D]::PostMessageW($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero); Start-Sleep 1; Pic $h ask-window; [D]::Press($esc); Alive $p $at ask
# question up, then the program it was about ends by itself
[D]::Press($esc); [D]::Press($ctrl, $alt, 0x31); [D]::Press($ctrl, 0x43); Start-Sleep 1; [D]::Type($h, "ping -n 4 127.0.0.1`r"); Start-Sleep 1; [D]::Press($ctrl, $shift, 0x57); Start-Sleep 5; Pic $h ask-ended; [D]::Press($enter); Start-Sleep 1; Say "ended then enter: shells $(Kids $p), tabs $((Tabs).Count)"; Alive $p $at ended
# settings tab with everything
[D]::Press($ctrl, 0xBC); [D]::Press($ctrl, $shift, 0x54); Start-Sleep 1; [D]::Press($ctrl, 0xBC); [D]::Press($alt, $shift, 0x44); [D]::Press($ctrl, $shift, 0x57); Start-Sleep 1; Say "settings tab closed: shells $(Kids $p), tabs $((Tabs).Count)"; Pic $h settings-closed
foreach ($i in 1..12) { [D]::Press($ctrl, $shift, 0x57); [D]::Press($enter); if ($p.HasExited) { break } }; Start-Sleep 2; Say "closed all: exited=$($p.HasExited)"; Alive $p $at end; Stop-It $p
