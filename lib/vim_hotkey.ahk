class VimHotkey{
  __New(Vim){
    this.Vim := Vim

    ; Built-in insert-mode j combinations.
    this.InsertJMapConf := Map(
      "j", "VimJJ",
      "h", "VimJH",
      "l", "VimJL",
      "n", "VimJN",
      "f", "VimJF",
      "g", "VimJG"
    )
    this.InsertJMapSend := Map(
      "j", "+^{Right}{BS}",
      "h", "^{Left}",
      "l", "^{Right}",
      "n", "{Delete}",
      "f", "{Left}",
      "g", "{Right}"
    )
    this.InsertJMapEnabledObj := ObjBindMethod(this, "InsertJMapEnabled")
    this.HandleInsertJMapObj := ObjBindMethod(this, "HandleInsertJMap")
    this.WordInsertBackspaceEnabledObj := ObjBindMethod(this, "WordInsertBackspaceEnabled")
    this.HandleWordInsertBackspaceObj := ObjBindMethod(this, "HandleWordInsertBackspace")

    ; Two-letter normal mode
    this.TwoLetterNormalIsSet := False
    this.TwoLetterNormalArray := Array()
    this.TwoLetterNormalEnabledObj := ObjBindMethod(this, "TwoLetterNormalEnabled")
  }

  HasInsertJMapEnabled(){
    for suffix, conf in this.InsertJMapConf {
      if(this.Vim.Conf[conf]["val"] == 1){
        return true
      }
    }
    return false
  }

  InsertJMapEnabled(HotkeyName){
    return this.Vim.IsVimGroup() && this.Vim.State.IsCurrentVimMode("Insert") && this.HasInsertJMapEnabled()
  }

  GetInsertJMapSend(suffix){
    ; Word reliably handles forward word deletion via Ctrl+Delete, while the
    ; generic select-next-word then Backspace sequence can be ignored there.
    if(suffix == "j" && WinActive("ahk_exe winword.exe")){
      return "^{Delete}"
    }
    return this.InsertJMapSend[suffix]
  }

  HandleInsertJMap(HotkeyName){
    out := InputHook("I T0.1 V L1")
    out.Start()
    out.Wait()
    if(StrLen(out.Input) != 1){
      return
    }

    suffix := out.Input
    if(!this.InsertJMapConf.Has(suffix)){
      return
    }

    conf := this.InsertJMapConf[suffix]
    if(this.Vim.Conf[conf]["val"] != 1){
      return
    }

    SendInput("{BackSpace 2}")
    SendInput(this.GetInsertJMapSend(suffix))
  }

  WordInsertBackspaceEnabled(HotkeyName){
    return this.Vim.IsVimGroup() && this.Vim.State.IsCurrentVimMode("Insert") && WinActive("ahk_exe winword.exe")
  }

  TryGetWordSelection(){
    try {
      word := ComObjActive("Word.Application")
      if !word {
        return ""
      }
      selection := word.Selection
      if !selection {
        return ""
      }
      return selection
    } catch Error {
      return ""
    }
  }

  WordHasSelection(){
    selection := this.TryGetWordSelection()
    if !selection {
      return false
    }
    try {
      return selection.Range.Start != selection.Range.End
    } catch Error {
      return false
    }
  }

  HandleWordInsertBackspace(HotkeyName){
    if(this.WordHasSelection()){
      selection := this.TryGetWordSelection()
      if selection {
        try {
          selection.Delete()
          return
        } catch Error {
        }
      }
    }
    SendInput("{BackSpace}")
  }

  IsConflictingInsertJPair(Pair){
    if(StrLen(Pair) != 2){
      return false
    }

    key1 := SubStr(Pair, 1, 1)
    key2 := SubStr(Pair, 2, 1)
    if(key1 == "j" && this.InsertJMapConf.Has(key2)){
      return this.Vim.Conf[this.InsertJMapConf[key2]]["val"] == 1
    }
    if(key2 == "j" && this.InsertJMapConf.Has(key1)){
      return this.Vim.Conf[this.InsertJMapConf[key1]]["val"] == 1
    }
    return false
  }

  TwoLetterNormalEnabled(HotkeyName){
    Return this.Vim.IsVimGroup() && (this.Vim.State.StrIsInCurrentVimMode("Insert")) && this.TwoLetterNormalIsSet
  }

  TwoLetterEnterNormal(EndKey, HotkeyName){
    Out := InputHook("I T0.1 V L1")
    Out.Start()
    Out.Wait()
    if(Out.Input == EndKey){
      SendInput("{BackSpace 2}")
      this.Vim.State.SetNormal()
    }
  }

  SetTwoLetterMap(Key1, Key2){
    EnterNormal := ObjBindMethod(this, "TwoLetterEnterNormal")
    EnterNormal1 := EnterNormal.Bind(Key2)
    EnterNormal2 := EnterNormal.Bind(Key1)
    HotKey1 := "~" Key1
    HotKey2 := "~" Key2
    HotKey(HotKey1, EnterNormal1)
    HotKey(HotKey2, EnterNormal2)
    this.TwoLetterNormalArray.Push(HotKey1)
    this.TwoLetterNormalArray.Push(HotKey2)
  }

  SetTwoLetterMaps() {
    HotIf(this.TwoLetterNormalEnabledObj)
    this.TwoLetterNormalIsSet := False
    for value in this.TwoLetterNormalArray {
      HotKey(value, "Off")
    }
    this.TwoLetterNormalArray := Array()

    Loop Parse, this.Vim.Conf["VimTwoLetter"]["val"], this.Vim.GroupDel {
      if(A_LoopField != ""){
        if(StrLen(A_LoopField) != 2){
          MsgBox("Two-letter should be exactly two letters: " A_LoopField)
          Continue
        }
        if(this.IsConflictingInsertJPair(A_LoopField)){
          Continue
        }
        this.TwoLetterNormalIsSet := True
        key1 := SubStr(A_LoopField, 1, 1)
        key2 := SubStr(A_LoopField, 2, 1)
        this.SetTwoLetterMap(key1, key2)
      }
    }
    HotIf()
  }

  SetInsertJMap(){
    HotIf(this.InsertJMapEnabledObj)
    HotKey("~j up", this.HandleInsertJMapObj)
    HotIf()
  }

  SetWordInsertBackspace(){
    HotIf(this.WordInsertBackspaceEnabledObj)
    HotKey("$BackSpace", this.HandleWordInsertBackspaceObj)
    HotIf()
  }

  Set(){
    this.SetInsertJMap()
    this.SetWordInsertBackspace()
    this.SetTwoLetterMaps()
  }
}
