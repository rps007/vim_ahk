#SingleInstance Force

; ====== Indicator GUI ======
global g_ModeGui := 0, g_ModeText := 0
ModeOverlay_Init() {
    global g_ModeGui, g_ModeText
    g_ModeGui := Gui('+AlwaysOnTop -Caption +ToolWindow +E0x20 +LastFound')
    g_ModeGui.BackColor := '0x101018'
    g_ModeText := g_ModeGui.AddText('w140 Center vModeText', 'VIM')
    g_ModeText.SetFont('s12', 'Segoe UI')
    g_ModeGui.Opt('+Border')
    ModeOverlay_Position()
    g_ModeGui.Show()
}
ModeOverlay_Position() {
    w := 140, h := 32
    x := (A_ScreenWidth - w) // 2
    y := A_ScreenHeight - h - 80
    g_ModeGui.Move(x, y, w, h)
}
ModeOverlay_Update(mode) {
    global g_ModeText, g_ModeGui
    if !g_ModeGui
        ModeOverlay_Init()
    mode := StrUpper(Trim(mode))
    color := '0xCCCCCC'
    switch mode {
        case 'NORMAL': color := '0x4DA3FF'
        case 'INSERT': color := '0x6BD66B'
        case 'VISUAL': color := '0xC06BFF'
        case 'REPLACE': color := '0xFF8F4D'
    }
    g_ModeText.Value := mode
    g_ModeText.Opt('c' . color)
    g_ModeGui.Show()
}
ModeOverlay_Init()

; ====== Receive WM_COPYDATA ======
OnMessage(0x004A, WM_COPYDATA)

WM_COPYDATA(wParam, lParam, msg, hwnd) {
    ; COPYDATASTRUCT = { dwData (UPtr), cbData (UPtr), lpData (Ptr) }
    cbData := NumGet(lParam, A_PtrSize, 'UPtr')
    pData  := NumGet(lParam, A_PtrSize*2, 'Ptr')
    if !pData
        return 0
    ; Expect UTF-16 text
    text := StrGet(pData, cbData//2, 'UTF-16')
    ModeOverlay_Update(text)
    return 1
}

; Optional: move overlay
!WheelUp::ModeOverlay_Position()
^!m:: {
    global g_ModeGui
    if WinGetMinMax(g_ModeGui.Hwnd) = -1
        g_ModeGui.Show()
    else
        g_ModeGui.Minimize()
}
