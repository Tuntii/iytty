<h1 align="center">iytty</h1>

<p align="center">
  A small, fast terminal for Windows, written only in <a href="https://github.com/iyilang/iyi">iyi</a>.<br>
  The name is iyi + tty.
</p>

<p align="center">
  <a href="https://github.com/Tuntii/iytty/releases/latest"><img src="https://img.shields.io/github/v/release/Tuntii/iytty" alt="Latest release"></a>
  <a href="https://github.com/Tuntii/iytty/actions/workflows/ci.yml"><img src="https://github.com/Tuntii/iytty/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Tuntii/iytty" alt="License: Apache-2.0"></a>
  <img src="https://img.shields.io/badge/iyi-0.22-blue" alt="iyi 0.22">
  <img src="https://img.shields.io/badge/platform-Windows-lightgrey" alt="Platform: Windows">
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#use">Use</a> ·
  <a href="#build">Build</a> ·
  <a href="#the-console">The console</a> ·
  <a href="#measured">Measured</a> ·
  <a href="#limits">Limits</a>
</p>

<p align="center">
  <img src="assets/demo.gif" width="860" alt="iytty printing colours, scripts and emoji; its lines wrapping anew as the window narrows and widens; vim scrolled by the wheel and clicked; a file of 50,000 lines printed in under half a second and scrolled back">
</p>

One window, one shell, nothing to set up: a single file of 0.6 MB that needs nothing but
Windows. There are no tabs, panes, settings, plugins or ligatures.

- **Resizing keeps your text.** Lines wrap anew, those in the scrollback too, and the cursor
  stays at its character. 10,000 lines take 7 to 24 ms.
- **Full-screen programs work.** vim gets the mouse and scrolls by wheel; hold Shift to
  select text instead. (Not on Windows 10: see [the console](#the-console).)
- **Fast.** The core reads 80 to 245 MB of output a second, and a full 120x30 frame takes
  1.3 ms to draw.
- **Colours and Unicode.** 16, 256 and 24-bit colours; bold, dim, italic, underline, strike
  and inverse; two-cell characters and colour emoji.
- **One language.** There is no C here: iyi calls ConPTY, Direct2D and DirectWrite itself.
  The core knows no operating system, so its tests run on Linux as well.

## Install

Download [iytty.exe](https://github.com/Tuntii/iytty/releases/latest/download/iytty.exe) and
run it. There is nothing to install and nothing else to download. The program is not signed,
so Windows may ask before it runs it the first time.

## Use

`iytty` runs PowerShell. `iytty vim notes.txt` runs that instead.

| | |
|---|---|
| Select | drag |
| Copy | Ctrl+Shift+C, or right click with a selection |
| Paste | Ctrl+Shift+V, or right click without one |
| Scroll | wheel, Shift+PageUp, Shift+PageDown |

Every other key goes to the program, Ctrl+C and Ctrl+V too. Where the console asks for whole
keys, as build 26100's does, Shift+Enter is not Enter to it.

A program that asks for the mouse gets its clicks, drags and wheel; with Shift held they
stay iytty's, as in the table. On the alternate screen of a program that does not ask, the
wheel sends arrow keys, three a notch.

## The console

Between a terminal and its programs Windows puts a console of its own, and iytty can only show
what that one tells. Windows 10's keeps to itself that a program wants the mouse, that it is
on the alternate screen and that a line wrapped. So on Windows 10 the wheel does not scroll
vim or Claude Code, and lines cut by the window's edge stay cut when the window grows.

On build 26100 (Windows Server 2025, the build of Windows 11 24H2) all of it works. The video
was made there, with the program from the releases. Builds between the two have not been tried.

## Build

On Windows, with [iyi](https://github.com/iyilang/iyi) 0.22 and the MSVC build tools:

    iyi build --release iytty.iyi -o iytty.exe

On Linux, this writes `iytty.obj` and prints the command that links it on Windows:

    iyi build --release --cross-compile --target x86_64-windows-msvc iytty.iyi -o iytty

Releases are built the first way, by [CI](.github/workflows/ci.yml); the numbers below are
from a program built the second way.

`iyi test test` runs the tests. The core's run anywhere; `test/pty_test.iyi` starts real
programs on a real console and does nothing outside Windows.

## Parts

- `iytty/`: the core, which knows no operating system. `term.iyi` reads the escape
  sequences, `screen.iyi` is the grid, `scrollback.iyi` the packed history, `reflow.iyi`
  wraps rows to another width, `width.iyi` has the width of each character, `keys.iyi` what
  keys send, `palette.iyi` the colours.
- `iytty/win/`: `pty.iyi` runs the shell on a pseudo console (ConPTY), `renderer.iyi` draws
  with Direct2D and DirectWrite, `window.iyi` is the window and its one thread.

## Measured

The core, on a Linux server limited to 3 CPUs, 120x30, best of five (`bench/core.iyi`):

| output | MB/s | scrollback, KB per 1000 lines |
|---|---:|---:|
| log, plain ASCII | 245 | 78 |
| log, 256 colours | 112 | 344 |
| a 24-bit colour per character | 133 | 772 |
| Turkish | 100 | 98 |
| Chinese, Japanese, Korean | 80 | |
| a full-screen program | 152 | |

Resizing with 10,000 lines of scrollback, between 120 and 80 columns, on the same server,
best of ten:

| scrollback | time |
|---|---:|
| log, plain ASCII | 6.8 ms |
| log, 256 colours | 13.2 ms |
| a 24-bit colour per character | 23.6 ms |
| Turkish | 7.9 ms |

The rest on a Windows 10 PC (19045), below normal priority.

A large file, 4 MB and 50,000 lines (`bench/console.iyi`):

| | time | of it in the core |
|---|---:|---:|
| `cat` (Git for Windows) | 1.52 s | 25 ms |
| `type` | 4.63 s | 26 ms |
| `type` in the window, from start to exit | 5.0 s | |

The rest of the time is the console's: a reader that throws the output away waits as long. On
build 26100, as in the video, `cat` took 0.37 s in the window.

A frame (`bench/render.iyi`, `bench/kilim_grid.iyi`), dense text in many colours:

| window | every row | one row | every row on kilim's canvas |
|---|---:|---:|---:|
| 120x30 | 1.3 ms | 0.35 ms | 6.2 ms |
| 210x55 | 7.8 ms | 0.39 ms | 24.4 ms |

Idle, iytty used no measurable CPU in two seconds. It holds 96 MB of private memory, 42 MB of it in
RAM; Direct2D without the graphics card would need 52 MB, but a full frame then takes
5.9 ms and 24.6 ms.

## Why not kilim's widgets

iytty uses [kilim](https://github.com/tuntii/kilim) for its Win32 and COM bindings only.
Its canvas (0.14) has one font, which is not monospaced: `i` is 3.9 wide and `W` 14.0. A
grid therefore needs a text call per character, and a frame costs three to five times as
much, as above.

## Limits

- When the window grows, nothing comes back from the scrollback. A line that began there
  stays cut at the top of the screen. The alternate screen is not wrapped anew; its program
  redraws it.
- Blanks at the end of a line, coloured ones too, are not wrapped but cut, as the console
  does it.
- Marks that do not combine into one character are dropped, and so are emoji joined from
  several.
- Programs get mouse events in the SGR form only (mode 1006 with 1000, 1002 or 1003), and
  none while the view is scrolled back.
- Git Bash's prompt loses the first key typed after a resize about every other time. It does
  so with no terminal involved too; programs that read keys the native way lost none.
- There is no word selection by double click and no scroll bar.
- Windows 10's own console also sometimes places text one cell off (seen once in Claude
  Code's prompt, until the next redraw) and echoes emoji typed at `cmd` as `��`.
- The font is Cascadia Mono, or Consolas where that is missing, at 12 points.

## License

[Apache-2.0](LICENSE), like iyi and kilim.
