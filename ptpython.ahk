#Requires AutoHotkey v2.0
#SingleInstance Force

ptconsoleLauncher := "C:\Users\jreed\.ptpython\launch_ptpython.bat"
ptconsoleWinTitle := "Python REPL (ptpython) ahk_exe WindowsTerminal.exe"

previousWindow := 0

^!+F6:: {
    global ptconsoleLauncher, ptconsoleWinTitle, previousWindow

    static launching := false

    if launching
        return

    DetectHiddenWindows(true)
    SetTitleMatchMode(2)

    hwnd := WinExist(ptconsoleWinTitle)

    if hwnd {
        if WinActive("ahk_id " hwnd) {
            ; Hide calculator
            WinHide("ahk_id " hwnd)

            ; Restore previous application
            if previousWindow && WinExist("ahk_id " previousWindow)
                WinActivate("ahk_id " previousWindow)
        } else {
            ; Remember current application
            previousWindow := WinExist("A")

            ; Show calculator
            WinShow("ahk_id " hwnd)
            WinActivate("ahk_id " hwnd)
        }
    } else {
        previousWindow := WinExist("A")
        launching := true

        try {
            Run(ptconsoleLauncher)

            hwnd := WinWait(ptconsoleWinTitle, , 15)

            if hwnd {
                WinShow("ahk_id " hwnd)
                WinActivate("ahk_id " hwnd)
            } else {
                MsgBox("Could not find ptpython window.")
            }
        } finally {
            launching := false
        }
    }
}
