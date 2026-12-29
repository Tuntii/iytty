# If something goes wrong

If your case is not here, [tell of it](https://github.com/Tuntii/iytty/issues): what you did, what
you expected, and what `iytty --version` says.

## Windows does not want to run it

"Windows protected your PC" comes up for programs that are not signed and that few people have
downloaded so far, and iytty is not signed. Choose **More info**, then **Run anyway**.

If Smart App Control is on in Windows 11, it may block iytty altogether. It has no exceptions for
single programs.

Download iytty only from [its releases](https://github.com/Tuntii/iytty/releases). They are built
by GitHub from the source that is there.

## The bottom of the window talks about settings.txt

A line of your settings file cannot be used. The message says which one and what it should be, and
all other lines count. Correct it and save, and the message is gone. [Settings](settings.md) has
every name and what it takes.

To begin anew, close iytty and delete `%APPDATA%\iytty\settings.txt`. Ctrl+, pressed twice makes a
new one.

## Another shell starts than the one I chose

If the program in `shell` does not start, PowerShell does. One that is not in `PATH` needs its full
path, in quotes if there are blanks in it:

    shell = "C:\Program Files\Git\bin\bash.exe" -i -l

For Linux on Windows (WSL) in each new tab, set `shell = wsl.exe`, or `shell = wsl.exe -d Debian`
for one distribution. For a single tab, click the arrow next to the **+**, or press
**Ctrl+Shift+L**; **Ctrl+Shift+P** lets you choose a distribution. `iytty --wsl` opens a window
with it.

## WSL tabs do not show the Linux folder or the heart

To let a WSL shell tell iytty its folder (OSC 7) and when commands start and end (OSC 133), put
this into `~/.bashrc`:

    __iytty_prompt() {
      local ec=$?
      printf '\e]133;D;%d\e\\\e]7;file://%s%s\e\\\e]133;A\e\\' "$ec" "$HOSTNAME" "${PWD// /%20}"
    }
    PROMPT_COMMAND="__iytty_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
    PS0='\e]133;C\e\\'

Then new WSL tabs and split panes open in the same Linux directory, and the heart shows running
and failed commands.

## A program does not get a key

iytty keeps some keys for itself, [this table](settings.md#keys) has them all. Give one back with
`none`, or choose others:

    key-find = none
    key-new-tab = ctrl+t

Microsoft's Chinese input method keeps Ctrl+Shift+F for itself. Give `key-find` another.

In Git Bash the first key after a resize is often lost. That is Git Bash's: it does the same
without a terminal.

## The background is grey instead of blurred

The blur is Windows' own. Windows 11 shows a plain grey instead when the window is not in front,
when a laptop saves power, or when transparency effects are off: Settings, Personalization,
Colors. `background-blur = off` leaves the background clear without the blur.

## A tab does not show its folder

PowerShell does not tell Windows which folder it is in. iytty reads it off the usual prompt,
`PS C:\Users>`. If yours looks different, let it tell the folder; put this into your `$PROFILE`:

    function prompt {
      $e = [char]27
      "$e]9;9;$PWD$e\" + "PS $PWD> "
    }

## It says that it cannot use the console of this Windows

iytty talks to a part of Windows that Microsoft does not document, and an update may have changed
it. Get [the newest iytty](https://github.com/Tuntii/iytty/releases/latest). If that says so too,
please tell of it with the version of Windows in the message. Until then Windows' own terminal
still works.

## iytty closed by itself

It writes what went wrong to `%APPDATA%\iytty\crash.txt`. Please put that into
[an issue](https://github.com/Tuntii/iytty/issues). Look through it first: there is no text of
yours in it but what a message of iytty's may quote.
