#Requires AutoHotkey v2.0
#Include TestApp.ahk
try {
    app := TestApp()
    app.ChangeMode('Up Priority')
    app.Press('Space', 1)
    stale := app.AHI.Keys[GetKeySC('Space')]
    app.CommitProfiles(app.Profiles.Items, 2)
    Check(app.Profiles.Active = 2 && Profiles(app.Profiles.Path).Active = 2 && app.Mode = 'Up Priority', 'Persist profile, preserve global SOCD')
    n := app.AHI.Events.Length
    stale.Call(1)
    Check(app.AHI.Events.Length = n && !app.Router.Down.Count, 'Old generation ignored')
    app.Press('Space', 1)
    Check(app.AHI.Events.Length = n && !app.Router.Down.Count, 'Held key repeat after switching must wait for release')
    app.Press('Space', 0)
    app.Press('Space', 1)
    Check(app.Router.Engine.Output.Has('up'), 'Fresh press works after release')
    app.Press('Space', 0)
    app.Press('H', 1), app.Press('P', 1), app.Press('H', 0)
    Check(app.Viewer.States['extra:' GetKeySC('P')], 'Native P keeps shared output')
    app.CommitProfiles(app.Profiles.Items, 1)
    Check(!app.AHI.Keys.Has(GetKeySC('H')) && !app.Router.Down.Count, 'Switch removes old mapping and releases P')
    app.AHI.FailCode := GetKeySC('H')
    failed := false
    try app.CommitProfiles(app.Profiles.Items, 2)
    catch
        failed := true
    Check(failed && app.Profiles.Active = 1 && app.Router.Profile.Id = 1 && !app.AHI.Keys.Has(GetKeySC('H')), 'Partial subscription failure rolls back')
    originalPath := app.Profiles.Path
    app.Profiles.Path := A_Temp '\missing-k630w-folder\profiles.ini'
    failed := false
    try app.CommitProfiles(app.Profiles.Items, 2)
    catch
        failed := true
    app.Profiles.Path := originalPath
    Check(failed && app.Profiles.Active = 1 && app.Router.Profile.Id = 1 && Profiles(originalPath).Active = 1, 'Write failure rolls back runtime and disk')
    app.AHI.FailAlways := true
    failed := false
    try app.CommitProfiles(app.Profiles.Items, 2)
    catch
        failed := true
    Check(failed && app.Stopping && !IsObject(app.Router) && !app.AHI.Keys.Count, 'Rollback failure stops all remapping')
    app.AHI.FailAlways := false
    app.Dispose()
    app := TestApp()
    app.Press('H', 1)
    app.CommitProfiles(app.Profiles.Items, 2)
    app.Press('H', 1)
    Check(!app.Router.Down.Has(GetKeySC('H')), 'Newly mapped held H must wait for release')
    app.Press('H', 0), app.Press('H', 1)
    Check(app.Router.Down.Has(GetKeySC('H')), 'H activates after fresh press')
    app.CommitProfiles(app.Profiles.Items, 1)
    app.CommitProfiles(app.Profiles.Items, 2)
    app.Press('H', 1)
    Check(!app.Router.Down.Has(GetKeySC('H')), 'Held key survives an intermediate unmapped profile')
    app.Press('H', 0)
    app.Press('Space', 1)
    app.AHI.FailUps := 1
    app.CommitProfiles(app.Profiles.Items, 1)
    Check(!app.Router.Owners.Count && app.Profiles.Active = 1, 'Transient key-up is retried before successful switch')
    app.Press('Space', 0), app.Press('Space', 1)
    app.AHI.FailUps := 99
    failed := false
    try app.CommitProfiles(app.Profiles.Items, 2)
    catch
        failed := true
    Check(failed && app.Stopping && IsObject(app.Router) && app.Router.Owners.Count && !app.AHI.Keys.Count, 'Permanent release error preserves pending output for retry and stops remapping')
    app.AHI.FailUps := 0
    app.StopRouting()
    Check(!IsObject(app.Router), 'Pending output release succeeds on later cleanup')
    FileAppend('PASS profile transactions: persistence, global SOCD, stale callbacks, shared P, rollback, write failure, safe stop`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if IsSet(app)
        app.Dispose()
}
ExitApp(0)
