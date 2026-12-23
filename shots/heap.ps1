. "$PSScriptRoot\lib.ps1"
# What of a search stays in memory: the same steps many times, each time after a collection.
@'
module heap
import std/gc::{GC}
import std/math::{Math}
import iytty/find::{Find}
import iytty/panes::{Rect}
import iytty/settings::{Settings}
import test/helper::*
t = term(120, 30, (0...10_100).map { |i| "\e[32m#{i}\e[m çay ocağı line #{i} the quick brown fox jumps over the lazy dog" }.join("\r\n"), 10_000)
s = Settings.new
r = Rect.new(0, 0, 1100, 600)
GC.collect
puts "at first: #{GC.stats}"
10.times do |k|
  30.times do |j|
    f = Find.new(t)
    "line #{k * 30 + j}".each_char do |c|
      f.type(c.ord.to_u16)
      while f.busy?
        f.work(4000)
      end
    end
    5.times do
      f.go(true)
      while f.busy?
        f.work(4000)
      end
      a = f.at
      t.select(a[0], a[1]) if a
      30.times { |y| f.marks(t.top_line + y) }
      f.lay(s, 1.0, r) { |x| x.size * 7 }
    end
  end
  before = GC.stats
  GC.collect
  puts "#{(k + 1) * 30} times: before #{before}, after #{GC.stats}"
end
'@ | Out-File -Encoding ascii heap.txt
[IO.File]::WriteAllText("$PWD\heap.iyi", [IO.File]::ReadAllText("$PWD\heap.txt").Replace('?ay oca??', "caf$([char]0xE9) \u011F"))
& iyi build --release heap.iyi -o heap.exe 2>&1 | Select-Object -Last 12
& .\heap.exe; exit $LASTEXITCODE
