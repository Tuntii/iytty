# The core next to Ghostty's own, by turns: the middle of so many runs, MB/s.
#
# Ghostty's benchmark, built for Windows with Zig 0.17.0 from the tag v1.4.0 or vt-1.1.0:
#   zig build -Demit-lib-vt -Demit-bench -Doptimize=ReleaseFast -Dcpu=baseline
# It needs three changes: src/benchmark/cli.zig prints what `b.run(.once)` answers as
# "ns {duration}"; src/build/SharedDeps.zig goes without pwd.h and unistd.h, which Windows does
# not have; and v1.4.0 takes src/benchmark/TerminalStream.zig of vt-1.1.0, for the two options.
#
# Run: iyi build --release bench/stream.iyi -o stream.exe
#      iyi build --release bench/write.iyi -o write.exe
#      .\write.exe 50
#      .\bench\ghostty.ps1 -Ghostty ghostty-bench.exe
param([Parameter(Mandatory)][string]$Ghostty, [string]$Iytty = '.\stream.exe', [string]$Texts = '.', [int]$Runs = 7)

# As Ghostty's window has them. By itself the benchmark keeps next to no scrollback and does not
# join emoji, both of which iytty does.
$app = '--grapheme-width=unicode', '--scrollback-max-bytes=50000000'

foreach ($f in Get-ChildItem $Texts\*.txt) {
  $a = @(); $b = @()
  foreach ($i in 1..$Runs) {
    if ((& $Iytty $f.FullName | Out-String) -match '([\d.]+) MB/s') { $a += [double]$Matches[1] }
    if ((cmd /c "`"$Ghostty`" +terminal-stream `"--data=$($f.FullName)`" $app 2>&1" | Out-String) -match 'ns (\d+)') { $b += $f.Length / [double]$Matches[1] * 1000 }
  }
  $a, $b = (($a | Sort-Object)[[Math]::Floor($Runs / 2)]), (($b | Sort-Object)[[Math]::Floor($Runs / 2)])
  '{0,-12}{1,8:0}{2,8:0}' -f $f.BaseName, $a, $b
}
