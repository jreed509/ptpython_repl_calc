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
| `mac/setup.sh` | Mac setup script. Installs the calculator outside Documents so the hotkey works from any app |
| `mac/launch_ptpython.command` | Starts ptpython from the `.venv` next to it in Terminal |
| `mac/toggle_ptpython.applescript` | Opens, focuses or minimizes the calculator window. Run from an Apple Shortcuts hotkey (`Ctrl+F12`) |
| `mac/ptpython-hammerspoon.lua` | Older Hammerspoon 1 hotkey (`Cmd+Shift+Alt+F6`), not needed with Shortcuts |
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

1. Install [uv](https://docs.astral.sh/uv/), then run the setup script from the repo folder:

   ```bash
   mac/setup.sh
   ```

   It installs the config, scripts and Python environment to `~/.local/share/ptpython_repl_calc`, then prints one line starting with `run script`.
2. In the Shortcuts app, create a shortcut with a **Run AppleScript** action and replace its contents with that line.
3. In the shortcut's details, add the keyboard shortcut `Ctrl+F12` (`Fn+Ctrl+F12` on a MacBook).
4. Press it once and allow Shortcuts to control Terminal.

Run `mac/setup.sh` again after editing `config/config.py` or the scripts in `mac`. The shortcut itself doesn't need to change.

#### If the hotkey only makes a ping sound

Shortcuts can save an F-key hotkey with an extra numeric keypad flag (`#`) that a MacBook keyboard doesn't match. The shortcut then works from the Services menu but not from the keyboard.

1. Find the saved entry. A `key_equivalent` of `^#\Uf70f` has the extra flag:

   ```bash
   defaults read pbs NSServicesStatus
   ```

2. Back up the settings:

   ```bash
   defaults export pbs ~/Library/Preferences/pbs-backup-ptpython.plist
   ```

3. Save it as plain `Ctrl+F12`, replacing `SHORTCUT-ID` with the ID from step 1:

   ```bash
   defaults write pbs NSServicesStatus -dict-add '"(null) - SHORTCUT-ID - runShortcutAsService"' '{ "key_equivalent" = "^\Uf70f"; }'
   ```

4. Refresh the services list:

   ```bash
   /System/Library/CoreServices/pbs -flush && /System/Library/CoreServices/pbs -update
   ```

If it still pings, log out and back in. Setting the key again in Shortcuts may bring the flag back.

#### If Terminal says `can't open input file`

The shortcut is running the launcher from a protected folder such as Documents. macOS can apply the permissions of the app that was in front when the hotkey was pressed, so it works from some apps and not others. Run `mac/setup.sh` and make sure the shortcut contains only the line it prints.

### Hammerspoon hotkey (older alternative)

This needs Hammerspoon 1, which is deprecated. Hammerspoon 2 doesn't run Lua.

1. Copy `mac/ptpython-hammerspoon.lua` to `~/.hammerspoon/Spoons/` and set `ptconsoleCommand` in it to the full path of `launch_ptpython.command`.
2. Add `local ptpython = require("spoons.ptpython-hammerspoon")` to `~/.hammerspoon/init.lua`.

### Touch Bar button (optional)

This presses the Hammerspoon hotkey. With the Shortcuts setup, add that shortcut to the Touch Bar instead. Create a new Shortcut that runs this AppleScript, then add it to the Touch Bar:

```applescript
tell application "System Events"
    key code 97 using {command down, shift down, option down}
end tell
```

You may have to add several services under Privacy > Accessibility to allow keystrokes from Shortcuts.
