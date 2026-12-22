# poise

A terminal for Windows, written only in [iyi](https://github.com/iyilang/iyi). One window,
one shell, nothing to set up.

- 16, 256 and 24-bit colours; bold, dim, italic, underline, strike, inverse
- UTF-8, two-cell characters, colour emoji
- 10,000 lines of scrollback, selection, copy and paste, resizing
- the alternate screen, so vim and Claude Code work

There are no tabs, panes, settings, plugins or ligatures.

## Use

`poise` runs PowerShell. `poise vim notes.txt` runs that instead.

| | |
|---|---|
| Select | drag |
| Copy | Ctrl+Shift+C, or right click with a selection |
| Paste | Ctrl+Shift+V, or right click without one |
| Scroll | wheel, Shift+PageUp, Shift+PageDown |

Every other key goes to the program, Ctrl+C and Ctrl+V too.

## Build

On Windows, with iyi 0.22 and the MSVC build tools:

    iyi get
    iyi build --release poise.iyi -o poise.exe

On Linux, `iyi build --release --cross-compile --target x86_64-windows-msvc poise.iyi -o poise`
writes `poise.obj` and prints the command that links it on Windows. The numbers below are
from a program built that way; the build on Windows itself has not been tried.

`iyi test test` runs the tests. The core's run anywhere; `test/pty_test.iyi` starts real
programs on a real console and does nothing outside Windows.

## Parts

- `poise/`: the core, which knows no operating system. `term.iyi` reads the escape
  sequences, `screen.iyi` is the grid, `scrollback.iyi` the packed history, `width.iyi`
  the width of each character, `keys.iyi` what keys send, `palette.iyi` the colours.
- `poise/win/`: `pty.iyi` runs the shell on a pseudo console (ConPTY), `renderer.iyi` draws
  with Direct2D and DirectWrite, `window.iyi` is the window and its one thread.

## Measured

The core, on a Linux server limited to 3 CPUs, 120x30, best of five (`bench/core.iyi`):

| output | MB/s | scrollback, KB per 1000 lines |
|---|---:|---:|
| log, plain ASCII | 247 | 78 |
| log, 256 colours | 107 | 344 |
| a 24-bit colour per character | 137 | 772 |
| Turkish | 97 | 98 |
| Chinese, Japanese, Korean | 78 | |
| a full-screen program | 150 | |

The rest on a Windows 10 PC (19045), below normal priority.

A large file, 4 MB and 50,000 lines (`bench/console.iyi`):

| | time | of it in the core |
|---|---:|---:|
| `cat` (Git for Windows) | 1.54 s | 27 ms |
| `type` | 4.73 s | 29 ms |
| `type` in the window, from start to exit | 5.0 s | |

The time is the Windows console's: a reader that throws the output away waits as long.

A frame (`bench/render.iyi`, `bench/kilim_grid.iyi`), dense text in many colours:

| window | every row | one row | every row on kilim's canvas |
|---|---:|---:|---:|
| 120x30 | 1.3 ms | 0.35 ms | 6.2 ms |
| 210x55 | 7.8 ms | 0.39 ms | 24.4 ms |

Idle, poise used no measurable CPU in two seconds. It holds 96 MB of private memory, 42 MB of it in
RAM; Direct2D without the graphics card would need 52 MB, but a full frame then takes
5.9 ms and 24.6 ms.

## Why not kilim's widgets

poise uses [kilim](https://github.com/tuntii/kilim) for its Win32 and COM bindings only.
Its canvas (0.14) has one font, which is not monospaced: `i` is 3.9 wide and `W` 14.0. A
grid therefore needs a text call per character, and a frame costs three to five times as
much, as above.

## Limits

- Resizing does not rewrap lines.
- Marks that do not combine into one character are dropped, and so are emoji joined from
  several.
- Programs get no mouse events. There is no word selection by double click and no scroll bar.
- The console in between is the one Windows ships. Windows 10's sometimes places text one
  cell off (seen once in Claude Code's prompt, until the next redraw) and echoes emoji
  typed at `cmd` as `��`.
- The font is Cascadia Mono, or Consolas where that is missing, at 12 points.
