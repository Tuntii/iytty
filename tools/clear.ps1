param([string]$Exe); $ErrorActionPreference = 'Stop'; Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\clear.exe" -TypeDefinition 'using System; class P { static void Main() { Console.Write(new string((char)97, 200)); Console.Clear(); Console.WriteLine("one"); Console.WriteLine("two"); Console.WriteLine("three"); System.Threading.Thread.Sleep(20000); } }'
$env:APPDATA = "$env:TEMP\w"; New-Item -ItemType Directory -Force "$env:APPDATA\iytty" | Out-Null; "updates = off`nconfirm-close = off`nwindow-columns = 80" | Out-File -Encoding ascii "$env:APPDATA\iytty\settings.txt"
$p = Start-Process $Exe -ArgumentList "$PWD\clear.exe" -PassThru; Start-Sleep 5; $p.Refresh()
$w = [Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle)
$t = $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl')).GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(-1)
"     after Console.Clear: " + ($t.TrimEnd() -replace "`r" -replace "`n", '|' -replace ' {5,}', '<blanks>'); Stop-Process -Id $p.Id -Force
