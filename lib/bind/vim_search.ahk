#HotIf Vim.IsVimGroup() and (Vim.State.IsCurrentVimMode("Vim_Normal"))
/::
{
  SendInput("^f")
  ; Keep focus in app search UI (Word can lose it when caret refresh refocuses).
  Vim.State.SetMode("Insert", 0, 0, -1, false)
}

*::
{
  ClipSaved := ClipboardAll()
  A_Clipboard := ""
  SendInput("^{Left}+^{Right}^c")
  ClipWait(1)
  SendInput("^f^v!f")
  A_Clipboard := ClipSaved
  ; Keep focus in app search UI (Word can lose it when caret refresh refocuses).
  Vim.State.SetMode("Insert", 0, 0, -1, false)
}

n::SendInput("{F3}")
+n::SendInput("+{F3}")

#HotIf
