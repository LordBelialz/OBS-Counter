#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent()

configPath := A_ScriptDir "\config.json"
countPath := A_ScriptDir "\count.txt"
statePath := A_ScriptDir "\state.js"
count := 0
configText := ""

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
A_TrayMenu.Add("Reload configuration", (*) => Reload())
A_TrayMenu.Add("Open counter folder", (*) => Run(A_ScriptDir))
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())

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
    global count, configText, countPath, statePath
    Critical("On")
    try {
        AtomicWrite(countPath, String(count))
        AtomicWrite(statePath, "window.counterState = { count: " count ", config: " configText " };`n")
        A_IconTip := "OBS Counter: " count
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
