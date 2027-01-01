-- Opens, focuses or minimizes the ptpython calculator window in Terminal.
-- mac/setup.sh installs this and prints the line that runs it from a shortcut.

-- Titles set by ptpython while it runs, and by the launcher before and after
property calcTitles : {"Python REPL (ptpython)", "ptpython_repl_calc"}

on run
	-- Installed by mac/setup.sh, outside Documents so that macOS never blocks it
	set launcher to (POSIX path of (path to home folder)) & ".local/share/ptpython_repl_calc/mac/launch_ptpython.command"
	set wasFront to (application "Terminal" is running) and (frontmost of application "Terminal")

	tell application "Terminal"
		-- Find the calculator by its tab title
		repeat with w in (get windows)
			try
				set t to selected tab of w
				if calcTitles contains (custom title of t) then
					if not (busy of t) then
						-- ptpython was exited: replace the finished window
						if (count of tabs of w) is 1 then close w
						exit repeat
					end if
					if wasFront and (frontmost of w) and not (miniaturized of w) then
						set miniaturized of w to true
						return
					end if
					set miniaturized of w to false
					set index of w to 1
					activate
					return
				end if
			end try
		end repeat
	end tell

	do shell script "open -b com.apple.Terminal " & quoted form of launcher
	tell application "Terminal" to activate
end run
