#!/bin/zsh
echo -ne "\033]0;ptpython_repl_calc\007"
# Repo root, found from this script's location
repo="${0:A:h:h}"
"$repo/.venv/bin/ptpython" --config-file "$repo/config/config.py"
# ptpython changes the title, so restore it for toggle_ptpython.applescript
echo -ne "\033]0;ptpython_repl_calc\007"
