#Requires AutoHotkey v2.0
#Include TestApp.ahk
try {
    app := TestApp()
    app.Press('2', 1), app.Press('2', 0)
    events := app.AHI.Events
    Check(events.Length = 2 && events[1][1] = 7 && events[1][2] = GetKeySC('1') && events[1][3] = 1 && events[2][3] = 0, '2 -> 1 target and press/release')
    app.Press('2', 1)
    callback := app.AHI.Keys[GetKeySC('2')]
    app.StopRouting()
    Check(events.Length = 4 && events[4][3] = 0, 'Cleanup releases held 1')
    callback.Call(1)
    Check(events.Length = 4, 'Stale callback ignored')
    FileAppend('PASS number remap: target, press/release, cleanup, stale callbacks`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if IsSet(app)
        app.Dispose()
}
ExitApp(0)
