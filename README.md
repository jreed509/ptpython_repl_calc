# PTPython REPL Calc

A [ptpython](https://github.com/prompt-toolkit/ptpython) setup used as a pop-up engineering calculator, an alternative to a qtconsole REPL calculator. A global hotkey opens, focuses or hides the calculator window.

## Repository layout

| Path | Purpose |
| --- | --- |
| `config/config.py` | ptpython config: loads `math`, `numpy`, `pint` (`u`, `Q_`, `to`, `mag`), auto-closing brackets, calculator shortcuts |
| `config/startup.py` | Optional imports for `PYTHONSTARTUP` |
| `windows/launch_ptpython.bat` | Starts ptpython from the conda env |
| `windows/ptpython.ahk` | AutoHotkey v2 script for the `Ctrl+Alt+Shift+F6` hotkey |
| `windows/ptpython.ini` | Old runtime state from an earlier AHK script, not used by the current one |
| `mac/launch_ptpython.command` | Starts ptpython from the conda env in Terminal |
| `mac/ptpython-hammerspoon.lua` | Hammerspoon hotkey (`Cmd+Shift+Alt+F6`) |
| `setup.ps1` | Windows setup script |

## Calculator shortcuts

With `config.py` installed:

- Starting a line with `+`, `*`, `/` or `%` uses the previous result (`_`). For example, `* 2` becomes `_ * 2`.
- Typing `- ` (minus then space) at the start of a line becomes `_ - `. A minus with no space stays a negative sign.
- Typing `.to` at the start of a line becomes `_.to`, for unit conversion with pint.
- Brackets and quotes close automatically, and wrap any selected text.

## Install on Windows

1. Install Python packages into a conda env (the default is `%LOCALAPPDATA%\miniconda3\envs\jupyter`):

   ```powershell
   conda install -n jupyter -c conda-forge ptpython numpy pint
   ```

2. Install AutoHotkey v2:

   ```powershell
   winget install AutoHotkey.AutoHotkey
   ```

3. From the repo folder, preview the setup, then run it:

   ```powershell
   .\setup.ps1 -WhatIf
   ```

   ```powershell
   .\setup.ps1 -StartNow
   ```

   If PowerShell blocks the script, run it with `powershell -ExecutionPolicy Bypass -File .\setup.ps1`.

`setup.ps1` does the following:

- Copies `config\config.py` and `config\startup.py` to `%LOCALAPPDATA%\prompt_toolkit\ptpython`. An existing file that differs is backed up as `<name>.bak-<timestamp>` first.
- Creates `ptpython.lnk` in the Startup folder, pointing at `windows\ptpython.ahk` in this repo, so the hotkey works after login. It warns about any other startup shortcut that runs a different ptpython `.ahk` file.
- Warns if AutoHotkey v2 or the conda env's `python.exe` is not found.

Options:

| Option | Effect |
| --- | --- |
| `-EnvPath <folder>` | Use a different conda env. Sets the `PTPYTHON_ENV` user environment variable, which `launch_ptpython.bat` reads. |
| `-ConfigDir <folder>` | Install the config somewhere other than `%LOCALAPPDATA%\prompt_toolkit\ptpython` |
| `-NoStartupShortcut` | Don't create the Startup shortcut |
| `-StartNow` | Start the AutoHotkey script when setup finishes |
| `-WhatIf` | Show what would change without changing anything |

The AHK script finds `launch_ptpython.bat` next to itself, so the repo can live anywhere. Run `setup.ps1` again after moving the repo so the shortcut points at the new location. Run it again after editing `config/config.py` to install the change.

## Install on Mac

1. Install `ptpython`, `numpy` and `pint` into a conda env.
2. Copy `config/config.py` to `~/Library/Application Support/ptpython/config.py`.
3. Edit `mac/launch_ptpython.command` so it activates your conda env.
4. Install Hammerspoon.
5. Copy `mac/ptpython-hammerspoon.lua` to `~/.hammerspoon/Spoons/` and set `ptconsoleCommand` in it to the full path of `launch_ptpython.command`.
6. Add `local ptpython = require("spoons.ptpython-hammerspoon")` to `~/.hammerspoon/init.lua`.

### Touch Bar button (optional)

Create a new Shortcut that runs this AppleScript, then add it to the Touch Bar:

```applescript
tell application "System Events"
    key code 97 using {command down, shift down, option down}
end tell
```

You may have to add several services under Privacy > Accessibility to allow keystrokes from Shortcuts.
