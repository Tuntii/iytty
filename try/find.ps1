. "$PSScriptRoot\lib.ps1"
$at = NewData find $usual
$i = [string][char]0x131; $s = [string][char]0x15F; $han = [string][char]0x6F22 + [char]0x5B57; $word = "$i$s${i}k"
[IO.File]::WriteAllLines("$at\t.txt", [string[]]@("$word two", "$han wide end", "plain end"), (New-Object Text.UTF8Encoding $false))
$p, $h = Start-It @() $exe $at
[D]::Type($h, "chcp 65001 >nul`r"); Start-Sleep 1; [D]::Type($h, "cls & type t.txt`r"); Start-Sleep 1
Say (Txt $h)
foreach ($w in $word, $han, [string]$han[1], 'wide', "$($han[1]) wide", $i, $s) {
  [D]::Press($ctrl, $shift, 0x46); Start-Sleep -Milliseconds 300; [D]::Type($h, $w); Start-Sleep 1; Say "== typed $(([int[]][char[]]$w | % { '{0:x}' -f $_ }) -join ' '): $(Sel $h)"; Pic $h "box$([int]$w[0])-$($w.Length)"
  $b = [Windows.Automation.AutomationElement]::FromHandle($h).FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition) | ? { $_.Current.ControlType -eq [Windows.Automation.ControlType]::Edit }
  foreach ($e in $b) { $v = $e.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value; Say "   box holds: $(([int[]][char[]]$v | % { '{0:x}' -f $_ }) -join ' ')" }
  [D]::Press($esc); Start-Sleep -Milliseconds 300
}
Alive $p $at end; Stop-It $p
