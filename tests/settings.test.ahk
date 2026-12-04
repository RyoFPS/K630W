#Requires AutoHotkey v2.0
#Include ..\src\Socd.ahk
#Include ..\src\Settings.ahk
path := A_Temp '\k630w-test-' DllCall('GetCurrentProcessId') '.ini'
try {
    s := Settings(path)
    if s.Mode != 'Neutral' || s.Handle != '' || s.ViewerEnabled
        throw Error('First run defaults')
    s.SaveMode('First Input Priority')
    s.SaveHandle('HID\VID_1234&PID_5678')
    s.SaveViewerEnabled(true)
    s := Settings(path)
    if s.Mode != 'First Input Priority' || s.Handle != 'HID\VID_1234&PID_5678' || !s.ViewerEnabled
        throw Error('Persistence')
    s.SaveViewerEnabled(false)
    if Settings(path).ViewerEnabled
        throw Error('Viewer disabled persistence')
    IniWrite('invalid', path, 'Viewer', 'Enabled')
    if Settings(path).ViewerEnabled
        throw Error('Invalid viewer setting fallback')
    IniWrite('invalid', path, 'SOCD', 'Mode')
    if Settings(path).Mode != 'Neutral'
        throw Error('Invalid mode fallback')
    failed := false
    try Settings(A_Temp '\missing-k630w-directory\settings.ini').SaveMode('Neutral')
    catch
        failed := true
    if !failed
        throw Error('Write failure must propagate')
    FileAppend('PASS settings: defaults, persistence, invalid value, write failure`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message '`n', '*')
    ExitApp(1)
} finally {
    if FileExist(path)
        FileDelete(path)
}
ExitApp(0)
