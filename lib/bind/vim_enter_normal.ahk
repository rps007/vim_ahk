#HotIf Vim.IsVimGroup()
Esc::Vim.State.HandleEsc()
^[::Vim.State.HandleCtrlBracket()

#HotIf Vim.IsVimGroup() and Vim.State.IsCurrentVimMode("Insert") and (Vim.Conf["VimCapsLockNormal"]["val"] == 1)
*CapsLock::
{
  SetCapsLockState("Off")
  Vim.State.SetNormal()
}

#HotIf
