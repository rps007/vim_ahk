; === Mode Indicator for vim_ahk ===
; Shows a small bar with current mode at the bottom of the screen

; Create GUI once
Gui, +AlwaysOnTop -Caption +ToolWindow
Gui, Color, Black
Gui, Font, s12 Bold, Consolas
Gui, Add, Text, vModeText cWhite Center w200 h30, NORMAL
Gui, Show, x0 y99999 NoActivate ; y99999 = bottom of screen, adjust as needed

; Function to update the mode text
SetMode(mode) {
    global
    if (mode = "i")
        text := "INSERT"
    else if (mode = "v")
        text := "VISUAL"
    else
        text := "NORMAL"

    GuiControl,, ModeText, %text%
}

; Example hooks — call these inside your vim_ahk mode switches:
; (Replace with real mode-change calls in vim_ahk)
^!n::SetMode("n")  ; Ctrl+Alt+N = Normal
^!i::SetMode("i")  ; Ctrl+Alt+I = Insert
^!v::SetMode("v")  ; Ctrl+Alt+V = Visual
return
