#Requires AutoHotkey v2.0
#Include ..\src\Main.ahk
class ViewerTestDriver {
    Events := []
    SendKeyEvent(id, code, state) {
        this.Events.Push([id, code, state])
    }
}
AssertViewer(value, message) {
    if !value
        throw Error(message)
}
path := A_Temp '\k630w-viewer-' DllCall('GetCurrentProcessId') '.ini'
try {
    app := {Target: 7, Stopping: false, NumberHeld: false, AHI: ViewerTestDriver(), Settings: Settings(path), SetupIds: [], Subscribed: [], Outputs: Map('up', 0x11, 'left', 0x1E, 'down', 0x1F, 'right', 0x20)}
    ObjSetBase(app, RemapApp.Prototype)
    app.Viewer := InputViewer(ObjBindMethod(app, 'HideViewer'))
    app.Engine := Socd('Neutral', ObjBindMethod(app, 'Emit'))
    app.BuildMenu()
    AssertViewer(!app.Viewer.Visible, 'Default hidden')
    app.KeyEvent('left', 1)
    app.KeyEvent('right', 1)
    AssertViewer(!app.Viewer.States['left'] && !app.Viewer.States['right'], 'Viewer must show neutral after SOCD')
    app.ChangeMode('Last Input Priority')
    AssertViewer(!app.Viewer.States['left'] && app.Viewer.States['right'], 'Viewer follows mode change')
    app.NumberEvent(1)
    AssertViewer(app.Viewer.States['one'], 'Viewer follows number remap')
    active := WinExist('A')
    app.SetViewerEnabled(true)
    AssertViewer(app.Viewer.Visible && WinExist('ahk_id ' app.Viewer.Window.Hwnd), 'Show viewer')
    AssertViewer(WinExist('A') = active, 'Show must not steal focus')
    AssertViewer(InStr(app.Viewer.Cells['right'].Text, '[ON]') && InStr(app.Viewer.Cells['one'].Text, '[ON]'), 'Opening while held shows current output')
    AssertViewer(Settings(path).ViewerEnabled, 'Enabled saved')
    app.Viewer.Close()
    AssertViewer(!app.Viewer.Visible && !Settings(path).ViewerEnabled, 'X hides viewer and saves disabled')
    n := app.AHI.Events.Length
    app.KeyEvent('right', 0)
    AssertViewer(app.Viewer.States['left'] && app.AHI.Events.Length > n, 'Hidden viewer must not stop remapping')
    app.NumberEvent(0)
    app.SetViewerEnabled(true)
    AssertViewer(InStr(app.Viewer.Cells['left'].Text, '[ON]') && !InStr(app.Viewer.Cells['one'].Text, '[ON]'), 'Reopen shows latest states')
    app.Cleanup()
    AssertViewer(!app.Engine.Output.Count && !app.NumberHeld, 'Cleanup releases outputs with viewer')
    FileAppend('PASS viewer: SOCD, mode change, number, visibility, persistence, no focus steal, close, cleanup`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if FileExist(path)
        FileDelete(path)
}
ExitApp(0)
