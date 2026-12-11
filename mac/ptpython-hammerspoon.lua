local ptconsoleCommand = "/Users/jreed509/Library/Mobile Documents/com~apple~CloudDocs/Documents/Engineering Tools/PC Calculator App/calculator/ptpython_repl_calc/launch_ptpython.command"
local ptconsolePID = nil

hs.hotkey.bind({"cmd", "shift", "alt"}, "F6", function()
    local win = nil

    if ptconsolePID then
        win = hs.fnutils.find(hs.window.allWindows(), function(w)
            return w:application():pid() == ptconsolePID
        end)
    end

    if win then
        if win == hs.window.frontmostWindow() then
            win:minimize()
        else
            win:unminimize()
            win:focus()
        end
    else
        -- Launch the command and store PID
        local quotedPath = string.format('"%s"', ptconsoleCommand)

        local appleScript = string.format([[
            tell application "Terminal"
                activate
                do script %q
                delay 0.5
                set frontWin to front window
                return id of frontWin
            end tell
        ]], quotedPath)

        local success, result = hs.osascript.applescript(appleScript)
        if success and result then
            local launchedWin = hs.fnutils.find(hs.window.allWindows(), function(w)
                return w:id() == tonumber(result)
            end)
            if launchedWin then
                ptconsolePID = launchedWin:application():pid()
                print("Stored ptconsole PID:", ptconsolePID)
            end
        else
            print("Failed to launch ptconsole:", result)
        end
    end
end)
