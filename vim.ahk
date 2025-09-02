#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\lib\vim_ahk.ahk
Vim := VimAhk(A_LineFile)
; ===================== Mode indicator bridge (AHK v2) =====================

; --- Send current mode via WM_COPYDATA to the indicator GUI ---
SendModeToIndicator(mode) {
    ; Find the indicator window (adjust the search if you renamed it)
    DetectHiddenWindows true

    ; Try to find any AutoHotkey GUI that contains our default title text
    win := WinExist("VIM ahk_class AutoHotkeyGUI")
    if !win {
        ; Fallback: grab the first AHK GUI (you can refine this later)
        win := WinExist("ahk_class AutoHotkeyGUI")
        if !win {
            FileAppend("No GUI window found\n", "vim_main_debug.log")
            return false
        }
    }
    FileAppend("Sending mode: " mode " to window: " win "\n", "vim_main_debug.log")

    ; Prepare UTF-16 payload
    msg := Trim(mode)
    buf := Buffer((StrLen(msg) + 1) * 2)
    StrPut(msg, buf, "UTF-16")

    ; COPYDATASTRUCT
    cds := Buffer(A_PtrSize * 3, 0)
    NumPut "UPtr", 1,         cds, 0               ; dwData (unused)
    NumPut "UPtr", buf.Size,  cds, A_PtrSize       ; cbData
    NumPut "Ptr",  buf.Ptr,   cds, A_PtrSize * 2   ; lpData

    SendMessage 0x004A, 0, cds.Ptr, , "ahk_id " win  ; WM_COPYDATA
    return true
}

; --- Read current mode from the VimAhk object ---
GetCurrentVimMode() {
    global Vim
    try {
        ; The VimAhk object stores the mode in State.Mode
        if Vim.State.Mode != ""
            return Vim.State.Mode
    }
    catch {
        ; ignore and try other approaches
    }
    
    try {
        ; Fallback for other possible property names
        if Vim.mode != ""
            return Vim.mode
    }
    catch {
        ; ignore
    }
    
    try {
        if Vim.Mode != ""
            return Vim.Mode
    }
    catch {
        ; ignore
    }
    
    try {
        if HasMethod(Vim, "GetMode")
            return Vim.GetMode()
    }
    catch {
        ; ignore
    }
    
    try {
        if HasMethod(Vim, "CurrentMode")
            return Vim.CurrentMode()
    }
    catch {
        ; ignore
    }
    
    return ""  ; unknown
}



; --- Poll for changes and notify the indicator ---
global __prevMode := ""
__ModeWatcher() {
    global __prevMode
    mode := GetCurrentVimMode()
    FileAppend("Mode watcher called, mode: '" mode "'\n", "vim_main_debug.log")
    if !mode
        return

    ; Normalize labels (pretty print)
    m := StrUpper(mode)
    if (m = "N")      || (m = "NORMAL MODE")   ; handle short/alt labels
        mode := "NORMAL"
    else if (m = "I") || (m = "INSERT MODE")
        mode := "INSERT"
    else if (m = "V") || (m = "VISUAL MODE")
        mode := "VISUAL"
    else if InStr(m, "REPL")
        mode := "REPLACE"

    if (mode != __prevMode) {
        __prevMode := mode
        FileAppend("Mode changed to: " mode "\n", "vim_main_debug.log")
        SendModeToIndicator(mode)
    }
}

; Start the watcher: check 10 times/second (adjust if you like)
SetTimer __ModeWatcher, 100

; Also push an initial state once Vim is ready
SetTimer () => (SendModeToIndicator(GetCurrentVimMode())), -300
; ================== /Mode indicator bridge ==================

