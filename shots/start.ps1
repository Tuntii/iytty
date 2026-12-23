# Only the start, with many samples by turns: the settings screen's build, step 3 and step 4.
. "$PSScriptRoot\lib.ps1"
$exe = @{ four = "$PWD\iytty_new.exe" }
foreach ($b in @(@('old', 'origin/feat/settings-screen'), @('three', '2d8dc1337ea98b74abf2e6ba7d91d44e600840e7'))) {
  git worktree add -q --detach "w_$($b[0])" $b[1]
  $a = Start-Process iyi -ArgumentList "build --release iytty.iyi -o ..\iytty_$($b[0]).exe" -PassThru -NoNewWindow -WorkingDirectory "w_$($b[0])"; $h_ = $a.Handle; $a.WaitForExit(); $exe[$b[0]] = "$PWD\iytty_$($b[0]).exe"
}
New-Item -ItemType Directory -Force "$env:TEMP\none" | Out-Null; $none = "$env:TEMP\none"
$t = @{}; foreach ($w in 'old', 'three', 'four') { $t[$w] = New-Object 'System.Collections.Generic.List[double]' }
foreach ($i in 1..200) { $o = if ($i % 2) { 'old', 'three', 'four' } else { 'four', 'three', 'old' }; foreach ($w in $o) { $t[$w].Add([M]::Exit($exe[$w], $none)) } }
foreach ($w in 'old', 'three', 'four') { "typed cmd /c exit, ${w}: $([M]::Say($t[$w])), $((Get-Item $exe[$w]).Length) bytes" }
exit 0
