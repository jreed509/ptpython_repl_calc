-- Opens, focuses or minimizes the ptpython calculator window in Terminal.
-- Paste into a "Run AppleScript" action in Shortcuts and give it a keyboard shortcut.

property launcher : "/Users/jreed509/Documents/ptpython_repl_calc/mac/launch_ptpython.command"
-- Titles set by ptpython while it runs, and by the launcher before and after
property calcTitles : {"Python REPL (ptpython)", "ptpython_repl_calc"}

on run
	set wasFront to (application "Terminal" is running) and (frontmost of application "Terminal")

	tell application "Terminal"
		-- Find the calculator by its tab title
		repeat with w in (get windows)
			try
				set t to selected tab of w
				if calcTitles contains (custom title of t) then
					if not (busy of t) then
						-- ptpython was exited: start it again in the same window
						do script (quoted form of launcher) in t
					else if wasFront and (frontmost of w) and not (miniaturized of w) then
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

		do script (quoted form of launcher)
		activate
	end tell
end run
