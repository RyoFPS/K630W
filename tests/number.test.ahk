#Requires AutoHotkey v2.0
#Include ..\src\Main.ahk
class FakeDriver {
    Events := []
    SendKeyEvent(id, code, state) {
        this.Events.Push([id, code, state])
    }
}
try {
    driver := FakeDriver()
    app := {Target: 7, Stopping: false, NumberHeld: false, AHI: driver, SetupIds: [], Subscribed: [], Viewer: InputViewer((*) => 0)}
    ObjSetBase(app, RemapApp.Prototype)
    app.NumberEvent(1)
    app.NumberEvent(0)
    if driver.Events.Length != 2 || driver.Events[1][1] != 7 || driver.Events[1][2] != GetKeySC('1') || driver.Events[1][3] != 1 || driver.Events[2][3] != 0
        throw Error('2 -> 1 must preserve target and down/up events')
    app.NumberEvent(1)
    app.Cleanup()
    if driver.Events.Length != 4 || driver.Events[4][2] != GetKeySC('1') || driver.Events[4][3] != 0
        throw Error('Exit must release held 1')
    app.NumberEvent(1)
    if driver.Events.Length != 4
        throw Error('No input after cleanup')
    FileAppend('PASS number remap: target, press/release, cleanup, stopped state`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message '`n', '*')
    ExitApp(1)
}
ExitApp(0)
