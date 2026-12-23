# An empty piece of text in Windows' managed client: whose fault is it that it falls over?
$one = @'
param($name, $id)
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
$c = [Windows.Automation.TextPattern]::Pattern; $w = [Windows.Automation.AutomationElement]::RootElement.FindFirst('Children', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ProcessIdProperty), ([int]$id)))
if (-not $w) { "typed ${name}: no window"; exit 9 }
$e = @($w) + @($w.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition)) | Where-Object { $p = $null; $_.TryGetCurrentPattern($c, [ref]$p) } | Select-Object -First 1
if (-not $e) { "typed ${name}: no text"; exit 9 }
$t = $e.GetCurrentPattern($c); "typed ${name}: $($e.Current.ClassName), all $($t.DocumentRange.GetText(-1).Length)"
$s = $t.GetSelection(); "typed ${name}: $($s.Count) selected"
if ($s.Count) { $r = $s[0] } else { $r = $t.DocumentRange.Clone(); [void]$r.MoveEndpointByRange('End', $r, 'Start') }
foreach ($n in 5, 0, -1) { "typed ${name}: up to $n"; "typed ${name}: [$($r.GetText($n))]" }
'@
$one | Out-File -Encoding ascii one.ps1
$notes = Start-Process notepad -PassThru; $con = Start-Process conhost.exe -ArgumentList 'cmd.exe /k title old' -PassThru; $our = Start-Process "$PWD\iytty_new.exe" -ArgumentList 'cmd.exe /k title ours' -PassThru; Start-Sleep 5
$cmd = (Get-CimInstance Win32_Process -Filter "ParentProcessId=$($con.Id)" | Where-Object Name -eq 'cmd.exe').ProcessId
foreach ($p in @('notepad', $notes.Id), @('conhost', $con.Id), @('conhost by cmd', $cmd), @('iytty', $our.Id)) { cmd /c "powershell -NoProfile -ExecutionPolicy Bypass -File one.ps1 -name `"$($p[0])`" -id $($p[1]) 2>&1" | Where-Object { $_ -match 'typed|Unhandled|GetText' }; "typed $($p[0]) ended: $LASTEXITCODE" }
exit 0
