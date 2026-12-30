# Trial only: times TranslateColorGlyphRun, and lets the bench call fallen_face.
f = 'iytty/win/font.iyi'
s = open(f, encoding='utf-8', newline='').read()
def sub(a, b):
    global s
    assert a in s, a
    s = s.replace(a, b, 1)
sub("  fun GdiFlush : Int32\n", "  fun GdiFlush : Int32\n  fun QueryPerformanceCounter(v : Int64*) : Int32\n")
sub("  getter quick : Int32 = 0\n", "  getter quick : Int32 = 0\n  getter spent : Int64 = 0_i64\n")
sub("      # IDWriteFactory2::TranslateColorGlyphRun\n", "      from = 0_i64\n      to = 0_i64\n      LibGlyphs.QueryPerformanceCounter(pointerof(from))\n")
sub("      release(layers)\n", "      LibGlyphs.QueryPerformanceCounter(pointerof(to))\n      @spent += to - from\n      release(layers)\n")
sub("  def fallen_face(", "  pub def fallen_face(")
open(f, 'w', encoding='utf-8', newline='').write(s)
