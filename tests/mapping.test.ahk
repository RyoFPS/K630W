#Requires AutoHotkey v2.0
#Include TestApp.ahk
try {
    app := TestApp()
    Check(app.AHI.Keys.Has(GetKeySC('Space')) && !app.AHI.Keys.Has(GetKeySC('E')), 'Space replaces E')
    app.Press('Space', 1)
    first := app.AHI.Events[1]
    Check(first[1] = 7 && first[2] = GetKeySC('W') && first[3] = 1 && app.Viewer.States['up'], 'Space -> W with viewer')
    app.Press('D', 1)
    Check(!app.Router.Engine.Output.Count && !app.Viewer.States['up'] && !app.Viewer.States['down'], 'Neutral Space + D')
    app.Press('D', 0)
    Check(app.Router.Engine.Output.Has('up'), 'Restore remaining Space')
    app.Press('Space', 0)
    last := app.AHI.Events[app.AHI.Events.Length]
    Check(last[2] = GetKeySC('W') && last[3] = 0 && !app.Viewer.States['up'], 'Release Space')
    app.StopRouting()
    Check(!app.AHI.Keys.Count, 'Remove subscriptions')
    FileAppend('PASS Space -> W: target, E unchanged, press/release, SOCD, viewer, cleanup`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if IsSet(app)
        app.Dispose()
}
ExitApp(0)
