#Requires AutoHotkey v2.0
#Include TestApp.ahk
try {
    app := TestApp()
    Check(!app.Viewer.Visible, 'Default hidden')
    app.Press('S', 1), app.Press('F', 1)
    Check(!app.Viewer.States['left'] && !app.Viewer.States['right'], 'Neutral after SOCD')
    app.ChangeMode('Last Input Priority')
    Check(!app.Viewer.States['left'] && app.Viewer.States['right'], 'Viewer follows SOCD mode')
    app.Press('2', 1)
    Check(app.Viewer.States['extra:2'], 'Number output')
    active := WinExist('A')
    app.SetViewerEnabled(true)
    Check(app.Viewer.Visible && WinExist('A') = active, 'Show without stealing focus')
    Check(InStr(app.Viewer.Cells['right'].Text, '[ON]') && app.Viewer.Extras.GetText(app.Viewer.Rows['extra:2'], 2) = '[ON]', 'Show held outputs')
    Check(Settings(app.Settings.Path).ViewerEnabled, 'Enabled persistence')
    app.Viewer.Close()
    Check(!app.Viewer.Visible && !Settings(app.Settings.Path).ViewerEnabled, 'X hides and persists')
    app.Press('F', 0), app.Press('2', 0)
    Check(app.Viewer.States['left'], 'Hidden viewer keeps input states')
    app.SetViewerEnabled(true)
    Check(InStr(app.Viewer.Cells['left'].Text, '[ON]') && app.Viewer.Extras.GetText(app.Viewer.Rows['extra:2'], 2) = '-', 'Reopen current state')
    app.CommitProfiles(app.Profiles.Items, 2)
    Check(app.Viewer.Rows.Has('extra:' GetKeySC('P')) && app.Mode = 'Last Input Priority', 'DBFZ extra output and global SOCD')
    Check(!app.Viewer.States['left'], 'Switch resets held outputs')
    FileAppend('PASS viewer: SOCD, number, visibility, persistence, focus, close, profile labels`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if IsSet(app)
        app.Dispose()
}
ExitApp(0)
