# Windows' own console: does this client compare the ends of its pieces?
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
$i = New-Object Diagnostics.ProcessStartInfo "$env:windir\System32\conhost.exe", 'cmd.exe /k title Own'; $i.UseShellExecute = $true; $p = [Diagnostics.Process]::Start($i); Start-Sleep 3
$c = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::IsTextPatternAvailableProperty), $true
$w = [Windows.Automation.AutomationElement]::RootElement.FindAll('Children', [Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.ClassName -eq 'ConsoleWindowClass' } | Select-Object -First 1
$x = $w.FindFirst('Subtree', $c); "typed own: $($w.Current.Name), $($x.Current.ClassName)"
$t = $x.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern); $e = [Windows.Automation.Text.TextPatternRangeEndpoint]
foreach ($k in 1..3) { foreach ($q in @('all', $t.DocumentRange), @('cursor', $t.GetSelection()[0])) { $r = $q[1]
  "typed own $($q[0]) $k`: " + $(try { $r.CompareEndpoints($e::End, $r, $e::Start) } catch { "threw $($_.Exception.InnerException.HResult)" }) + ', with a copy: ' + $(try { $r.CompareEndpoints($e::End, $r.Clone(), $e::Start) } catch { "threw $($_.Exception.InnerException.HResult)" }) } }
Stop-Process -Id $p.Id -Force; exit 0
