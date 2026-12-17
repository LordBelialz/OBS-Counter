#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent()

configPath := A_ScriptDir "\counter.json"
countPath := ""
activeCounterPath := A_ScriptDir "\Counter.active"
count := 0
configText := ""
activeUp := ""
activeDown := ""
activeReset := ""

countPath := ChooseCounterFile(true)
if countPath = ""
    ExitApp()

try {
    configText := FileRead(configPath, "UTF-8")
    if FileExist(countPath)
        count := Max(0, Integer(Trim(FileRead(countPath, "UTF-8"))))
    up := ReadHotkey("incrementHotkey", "^!F9")
    down := ReadHotkey("decrementHotkey", "^!F10")
    reset := ReadHotkey("resetHotkey", "")
    keys := Map()
    for key in [up, down, reset] {
        if key = ""
            continue
        if keys.Has(StrLower(key))
            throw Error("Duplicate hotkey: " key)
        keys[StrLower(key)] := true
    }
    if up != ""
        Hotkey(up, (*) => ChangeCount(1), "On")
    if down != ""
        Hotkey(down, (*) => ChangeCount(-1), "On")
    if reset != ""
        Hotkey(reset, (*) => ResetCount(), "On")
    activeUp := up
    activeDown := down
    activeReset := reset
    Publish()
} catch as err {
    MsgBox("Counter could not start:`n" err.Message, "Universal OBS Counter", "Iconx")
    ExitApp()
}

A_TrayMenu.Delete()
A_TrayMenu.Add("Increment", (*) => ChangeCount(1))
A_TrayMenu.Add("Decrement", (*) => ChangeCount(-1))
A_TrayMenu.Add("Set count...", (*) => SetCount())
A_TrayMenu.Add("Reset count...", (*) => ResetCount())
A_TrayMenu.Add()
A_TrayMenu.Add("Edit configuration", (*) => Run('notepad.exe "' configPath '"'))
A_TrayMenu.Add("Reload configuration", (*) => ReloadConfiguration())
A_TrayMenu.Add("Change counter file", (*) => ChangeCounterFile())
A_TrayMenu.Add("Open counter folder", (*) => Run(A_ScriptDir))
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())

ReloadConfiguration(*) {
    global configText, activeUp, activeDown, activeReset
    try {
        configText := FileRead(configPath, "UTF-8")
        up := ReadHotkey("incrementHotkey", "^!F9")
        down := ReadHotkey("decrementHotkey", "^!F10")
        reset := ReadHotkey("resetHotkey", "")

        keys := Map()
        for key in [up, down, reset] {
            if key = ""
                continue
            if keys.Has(StrLower(key))
                throw Error("Duplicate hotkey: " key)
            keys[StrLower(key)] := true
        }

        for key in [activeUp, activeDown, activeReset]
            if key != ""
                try Hotkey(key, "Off")

        if up != ""
            Hotkey(up, (*) => ChangeCount(1), "On")
        if down != ""
            Hotkey(down, (*) => ChangeCount(-1), "On")
        if reset != ""
            Hotkey(reset, (*) => ResetCount(), "On")

        activeUp := up
        activeDown := down
        activeReset := reset
        Publish()
    } catch as err {
        MsgBox("Could not reload configuration:`n" err.Message, "Universal OBS Counter", "Iconx")
    }
}

ChooseCounterFile(startup) {
    loop {
        selected := ShowCounterPicker()
        if selected = "" {
            if startup
                ExitApp()
            return ""
        }
        if selected = "[New counter...]"
            selectedPath := PromptNewCounter()
        else
            selectedPath := A_ScriptDir "\" selected ".count"

        if selectedPath != "" && FileExist(selectedPath)
            return selectedPath
    }
}

ShowCounterPicker() {
    global pickerGui, pickerDDL, pickerResult
    pickerResult := ""
    options := []
    options.Push("[New counter...]")
    Loop Files A_ScriptDir "\*.count" {
        name := RegExReplace(A_LoopFileName, "(?i)\.count$", "")
        options.Push(name)
    }
    
    pickerGui := Gui("+AlwaysOnTop", "Select Counter")
    pickerGui.SetFont("s10")
    pickerGui.Add("Text",, "Counter file:")
    pickerDDL := pickerGui.Add("DropDownList", "vSelected w260", options)
    pickerDDL.Choose(1)
    pickerGui.Add("Button", "w90", "Cancel").OnEvent("Click", CancelCounterPicker)
    pickerGui.Add("Button", "Default xp+100 w90", "OK").OnEvent("Click", ConfirmCounterPicker)
    pickerGui.Show("w300")
    WinWaitClose(pickerGui.Hwnd)
    return pickerResult
}

ConfirmCounterPicker(*) {
    global pickerGui, pickerResult
    values := pickerGui.Submit()
    pickerResult := values.Selected
    pickerGui.Destroy()
}

CancelCounterPicker(*) {
    global pickerGui, pickerResult
    pickerResult := ""
    pickerGui.Destroy()
}

PromptNewCounter() {
    result := InputBox("Enter a name for the new counter:", "New Counter", "w320 h130")
    if result.Result != "OK"
        return ""

    name := Trim(result.Value)
    name := RegExReplace(name, "(?i)\.count$", "")
    if name = "" || name = "." || name = ".." || RegExMatch(name, '[<>:"/\\|?*\r\n]') {
        MsgBox("Enter a valid file name without reserved characters.", "Invalid counter name", "Icon!")
        return ""
    }

    path := A_ScriptDir "\" name ".count"
    if FileExist(path)
        return path
    try {
        FileAppend("0", path, "UTF-8-RAW")
        return path
    } catch as err {
        MsgBox("Could not create counter file:`n" err.Message, "Universal OBS Counter", "Iconx")
        return ""
    }
}

ChangeCounterFile(*) {
    global count, countPath
    path := ChooseCounterFile(false)
    if path = ""
        return
    countPath := path
    try {
        count := Max(0, Integer(Trim(FileRead(countPath, "UTF-8"))))
        Publish()
    } catch as err {
        MsgBox("Could not read counter file:`n" err.Message, "Universal OBS Counter", "Iconx")
    }
}

ReadHotkey(name, fallback) {
    global configText
    if RegExMatch(configText, '"' name '"\s*:\s*"([^"\\]*)"', &match)
        return match[1]
    return fallback
}

ChangeCount(delta) {
    global count
    UpdateCount(Max(0, count + delta))
}

SetCount() {
    global count
    result := InputBox("Enter a nonnegative whole number:", "Set counter", "w320 h130", String(count))
    if result.Result != "OK"
        return
    value := Trim(result.Value)
    if !RegExMatch(value, "^\d{1,9}$") {
        MsgBox("Enter a whole number between 0 and 999999999.", "Invalid count", "Icon!")
        return
    }
    UpdateCount(Integer(value))
}

ResetCount() {
    if MsgBox("Reset the counter to zero?", "Reset counter", "YesNo Icon?") = "Yes"
        UpdateCount(0)
}

UpdateCount(value) {
    global count
    count := Min(999999999, Max(0, value))
    try Publish()
    catch as err
        MsgBox("Could not publish counter:`n" err.Message, "Universal OBS Counter", "Iconx")
}

Publish() {
    global count, countPath, activeCounterPath
    Critical("On")
    try {
        AtomicWrite(countPath, String(count))
        SplitPath(countPath, &fileName)
        AtomicWrite(activeCounterPath, fileName)
        A_IconTip := "OBS Counter: " count " (" fileName ")"
    } finally {
        Critical("Off")
    }
}

AtomicWrite(path, contents) {
    tmp := path ".tmp"
    if FileExist(tmp)
        FileDelete(tmp)
    FileAppend(contents, tmp, "UTF-8-RAW")
    Loop 5 {
        try {
            FileMove(tmp, path, 1)
            return
        } catch as err {
            if A_Index = 5
                throw err
            Sleep(30)
        }
    }
}
