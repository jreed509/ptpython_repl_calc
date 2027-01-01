#!/bin/zsh
# Installs the calculator to ~/.local/share/ptpython_repl_calc.
#
# macOS can apply the privacy permissions of whichever app is in front when the
# hotkey is pressed. Apps such as Safari can't read ~/Documents, so the hotkey
# must not run anything from there. Run this again after editing any of these files.
set -e
repo="${0:A:h:h}"
dest="$HOME/.local/share/ptpython_repl_calc"

mkdir -p "$dest/config" "$dest/mac"
cp "$repo/config/config.py" "$dest/config/"
cp "$repo/mac/launch_ptpython.command" "$repo/mac/toggle_ptpython.applescript" "$dest/mac/"
chmod +x "$dest/mac/launch_ptpython.command"

[[ -x "$dest/.venv/bin/python" ]] || uv venv "$dest/.venv"
uv pip install --python "$dest/.venv/bin/python" ptpython numpy pint pandas

echo "Installed to $dest"
echo "In Shortcuts, the Run AppleScript action should contain only this line:"
echo "run script POSIX file \"$dest/mac/toggle_ptpython.applescript\""
