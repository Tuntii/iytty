# Settings

iytty needs no settings. To change something, press **Ctrl+,** (Ctrl and the comma): the file
`%APPDATA%\iytty\settings.txt` opens in your text editor. The first time, iytty makes it, with
every setting in it and what that is now.

Each line is a setting:

    # A line that begins with # is a comment.
    theme = nord
    font = JetBrains Mono, Consolas
    font-size = 11.5
    background-opacity = 0.9

**Save the file and iytty changes at once**, in every window; nothing has to be started again.

A line that iytty cannot use changes nothing: what it would have set stays as it is without the
file, and the bottom of the window says what is wrong and where, for example
`settings.txt, line 4: font-size wants a number from 6 to 72, not "abc"`. The next key takes
the message away. If a setting is there twice, the last one counts. A comment needs a line of
its own.

## Colours

| setting | without the file | |
|---|---|---|
| `theme` | `iytty` | All colours at once: one of those below, or [your own](#a-theme-of-your-own). |
| `background` | the theme's | |
| `foreground` | the theme's | Text for which a program chose no colour. |
| `cursor-color` | the theme's | |
| `cursor-text` | `none` | The character under a block cursor. `none`: it takes the colour of its background. |
| `selection-background` | the theme's | |
| `selection-foreground` | `none` | Selected text. `none`: it keeps its colour. |
| `color0` to `color15` | the theme's | The sixteen colours programs choose from: black, red, green, yellow, blue, magenta, cyan, white, and the same eight bright. |

A colour is written as `#rrggbb`, or `#rgb` for short. One that you set goes before the theme's,
wherever its line is.

A program may change colours for itself (OSC 4 and 10 to 12). Those stay until it resets them,
whatever the file says.

The themes that come with iytty:

- dark: `iytty`, `catppuccin-mocha`, `dracula`, `gruvbox-dark`, `nord`, `one-half-dark`,
  `solarized-dark`, `tokyo-night`
- light: `iytty-light`, `catppuccin-latte`, `gruvbox-light`, `one-half-light`,
  `solarized-light`

### A theme of your own

Put a file into the folder `themes` next to the settings, say
`%APPDATA%\iytty\themes\mine.txt`, and write `theme = mine`. It has the settings of the table
above, without `theme`, and those of [the bar](#title-bar-and-tabs). What it leaves out is as in the theme `iytty`. A theme of yours goes
before one of iytty's with the same name. It is read again when you save it, too.

## Transparency

| setting | without the file | |
|---|---|---|
| `background-opacity` | `1` | From 0, clear, to 1. |
| `background-blur` | `off` | `on`: what is behind the window is blurred. It needs an opacity below 1. |

Only the background is clear. Text, the cursor, the selection and backgrounds that a program
sets stay opaque, so text is as easy to read as before.

With an opacity below 1, letters are smoothed in grey: ClearType, which smooths in colours,
needs to know what is behind a letter. Drawing takes as long as before.

The blur is Windows' own and not the same everywhere. Windows 10 blurs what is behind. Windows
11 (22H2 and later) uses its "acrylic", which is stronger and becomes a plain grey when the window is not in front, when a laptop saves power, or where
transparency effects are off in Windows' settings.

## Text

| setting | without the file | |
|---|---|---|
| `font` | `Cascadia Mono, Consolas` | The first of these that is installed. It should be monospaced: every character gets the same width. |
| `font-size` | `12` | In points, from 6 to 72; 10.5 works too. Letters are whole pixels high. |
| `font-weight` | `400` | From 100, thin, to 900. If the font does not have it, the nearest it has. |
| `font-weight-bold` | `700` | The same for bold text. |
| `line-height` | `1` | Times what the font asks for, from 0.8 to 3. |

Ctrl and + or - change the size of one window until the settings change or it closes; Ctrl+0
takes it back to `font-size`.

## Cursor

| setting | without the file | |
|---|---|---|
| `cursor-shape` | `block` | `block`, `bar` or `underline`. A program may ask for another: vim does. |
| `cursor-blink` | `off` | `on`: as fast as Windows is set to. While you type, and in a window you are not in, it does not blink. |

## Title bar and tabs

The bar has the heart, the tabs or the name of the only one, and the window's buttons. Its
colours come from the theme: these are for those who want others.

| setting | without the file | |
|---|---|---|
| `title-background` | the theme's | |
| `title-foreground` | the theme's | The names of the tabs behind. |
| `tab-background` | the theme's | The tab in front. |
| `tab-foreground` | the theme's | |
| `border-color` | the theme's | The line around the window. |
| `title-bar` | `always` | `tabs`: there is a bar only while there are two tabs or more. Without one, Alt+Space, then M and the arrow keys move the window, and Alt+F4 closes it. |
| `title-height` | `46` | From 24 to 100, in pixels of a display at 100%. |
| `title-font` | `Segoe UI` | |
| `title-font-size` | `9.75` | In points, from 6 to 32. |
| `tabs` | `top` | `bottom`: they have a bar of their own below the text. |
| `window-radius` | `12` | How round the window's corners are, from 0 to 40, in pixels of a display at 100%. A window that fills the display or half of it has none. |
| `tab-radius` | `15` | The same for the tabs, from 0 to 40. |

A tab is called what its program calls itself. A shell at its prompt is called by its name and
the folder it is in.

### The heart

| setting | without the file | |
|---|---|---|
| `heart` | `on` | `off`: there is none in the bar. A tab behind still gets its small one. |
| `heart-color` | `#f0323c` | |
| `heart-idle` | `^_^` | Its face while the shell waits for a command. |
| `heart-busy` | `>_<` | Its face while a command runs, from 0.3 seconds on. |
| `heart-failed` | `T_T` | Its face after a command that failed, until the next one. |

A face is an eye, a mouth and an eye, each one of these: `^ > < T _ - . o O x u n w = |`.
`heart-busy = off` and `heart-failed = off` leave that face out: the heart stays as at the
prompt.

A tab behind gets a small heart when its command is done, and a broken one when it failed. It
is gone once you look at the tab.

Whether a command failed is known of programs that `cmd` and PowerShell start: they end with
another number than 0. What is part of the shell itself, such as `dir` or `Get-Item`, tells
nobody. A shell that marks its commands (OSC 133) tells it of all of them.

## Panes

| setting | without the file | |
|---|---|---|
| `pane-style` | `line` | `line`: a thin line is between two panes. `card`: each pane is a card with round corners on the colour of the title bar, a lone one too. |
| `pane-text` | `0.75` | How strong text is in the panes that keys do not go to, from 0.2 to 1. For cards it is `1` without the file: a line is around the one you are in. |
| `pane-padding-x` | `14` | Between a pane's edge and its text where another pane or a card's edge is, from 0 to 200, in pixels of a display at 100%. |
| `pane-padding-y` | `8` | The same above and below. |
| `pane-border-color` | the theme's | The line between two panes. |
| `pane-gap` | `8` | Between two cards, and around them, from 0 to 60. |
| `pane-radius` | `10` | How round cards are, from 0 to 40. |
| `pane-focus-color` | the theme's | The line around the card that keys go to. |

## Window

| setting | without the file | |
|---|---|---|
| `padding-x` | `16` | Between the text and the left and right side, from 0 to 200, in pixels of a display at 100%. |
| `padding-top` | `6` | The same above. |
| `padding-bottom` | `16` | The same below. It becomes more when no further line fits. |
| `columns` | `120` | How many characters wide a new window is, from 10 to 1000. |
| `rows` | `30` | How many lines high, from 2 to 500. |

An open window keeps its size when the settings change. If the font or the space around it
changes, more or fewer characters fit.
