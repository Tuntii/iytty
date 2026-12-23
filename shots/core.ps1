# The core alone, thousands of rounds: what Windows says it holds after each twelfth of them. Three kinds at once.
iyi build --release test/probe.iyi -o probe.exe 2>&1 | Select-Object -Last 12
$jobs = foreach ($v in @(3000, 5), @(3000, 1), @(6000, 0)) {
  $i = New-Object Diagnostics.ProcessStartInfo "$PWD\probe.exe"; $i.UseShellExecute = $false; $i.RedirectStandardOutput = $true
  $i.EnvironmentVariables['ROUNDS'] = "$($v[0])"; $i.EnvironmentVariables['SIZES'] = "$($v[1])"
  [pscustomobject]@{ Name = "$($v[1]) sizes a round"; P = [Diagnostics.Process]::Start($i); T = $null }
}
foreach ($j in $jobs) { $j.T = $j.P.StandardOutput.ReadLineAsync() }
while ($jobs | Where-Object { $_.T }) {
  foreach ($j in $jobs) {
    if (-not $j.T -or -not $j.T.Wait(20)) { continue }
    $l = $j.T.Result
    if ($null -eq $l) { $j.T = $null; "typed $($j.Name): ended $($j.P.WaitForExit(5000)) $($j.P.ExitCode)"; continue }
    $j.P.Refresh(); $m = try { "$([Math]::Round($j.P.PrivateMemorySize64 / 1MB, 1)) MB of its own, $([Math]::Round($j.P.WorkingSet64 / 1MB, 1)) in RAM" } catch { 'gone' }
    "typed $($j.Name), $l, $m"; $j.T = $j.P.StandardOutput.ReadLineAsync()
  }
}
exit 0
