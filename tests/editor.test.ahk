#Requires AutoHotkey v2.0
#Include TestApp.ahk
try {
    app := TestApp()
    editor := ProfileEditor(app), app.Editor := editor
    Check(editor.Items.Length = 2 && editor.List.GetCount() = 1, 'Editor loads profiles and mappings')
    editor.CreateProfile('My Game')
    Check(editor.Items.Length = 3 && editor.Dirty && app.Profiles.Items.Length = 2, 'Create draft without saving')
    editor.ChooseKey(editor.ExtraSource, GetKeySC('H'))
    editor.ChooseKey(editor.ExtraOutput, GetKeySC('P'))
    editor.AddRow()
    draft := editor.Collect()
    Check(draft.Items[3].Extras[2][2] = GetKeySC('P'), 'Add custom mapping')
    editor.List.Modify(2, 'Select Focus')
    editor.ChooseKey(editor.ExtraOutput, GetKeySC('K'))
    editor.UpdateRow()
    Check(editor.Collect().Items[3].Extras[2][2] = GetKeySC('K'), 'Edit selected mapping')
    editor.DeleteRow()
    Check(editor.Collect().Items[3].Extras.Length = 1, 'Delete selected mapping')
    editor.ChooseKey(editor.ExtraSource, GetKeySC('H'))
    editor.ChooseKey(editor.ExtraOutput, GetKeySC('P'))
    editor.AddRow()
    editor.Save()
    Check(!IsObject(app.Editor) && app.Profiles.Active = 3 && app.Router.Profile.Extras[2][2] = GetKeySC('P'), 'Save applies and closes editor')
    editor := ProfileEditor(app), app.Editor := editor
    editor.CreateProfile('Unsaved')
    Check(Profiles(app.Profiles.Path).Items.Length = 3, 'Draft never writes disk')
    editor.Dirty := false
    editor.Close()
    Check(app.Profiles.Items.Length = 3, 'Cancel keeps saved data')
    FileAppend('PASS profile editor: load, draft, clone, add/edit/delete mapping, save/apply, cancel`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if IsSet(app)
        app.Dispose()
}
ExitApp(0)
