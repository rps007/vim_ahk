#Requires AutoHotkey v2.0

; Create a simple GUI window to show the current Vim mode
modeText := ""

winTitle := "VIM ahk_class AutoHotkeyGUI"

; Create the GUI

myGui := Gui("+AlwaysOnTop")
myGui.Title := winTitle
txt := myGui.AddText("vCenter w200 h60 cBlue", "Waiting for mode...")
txt.SetFont("s24 bold")
myGui.Show("w300 h80 Center")

; Handle WM_COPYDATA to receive mode updates
OnMessage(0x004A, WM_COPYDATA)

WM_COPYDATA(wParam, lParam, msg, hwnd) {
    try {
        bufSize := NumGet(lParam + A_PtrSize, "UPtr")
        bufPtr := NumGet(lParam + A_PtrSize * 2, "Ptr")
        mode := StrGet(bufPtr, bufSize // 2, "UTF-16")
        global txt
        txt.Text := mode
        FileAppend("Received mode: " mode "\n", "vim_mode_indicator_debug.log")
    }
    catch {
        FileAppend("Error receiving WM_COPYDATA\n", "vim_mode_indicator_debug.log")
    }
    return true
}
