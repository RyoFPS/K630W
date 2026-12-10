#Requires AutoHotkey v2.0
#Include ..\src\Profiles.ahk
Assert(value, message) {
    if !value
        throw Error(message)
}
path := A_Temp '\k630-profile-' DllCall('GetCurrentProcessId') '.ini'
try {
    store := Profiles(path)
    Assert(store.Items.Length = 2 && store.Active = 1, 'Migration defaults')
    Assert(store.Items[1].Directions['up'][1] = GetKeySC('Space'), 'Keep Space default')
    Assert(store.Items[2].Extras[2][1] = GetKeySC('H') && store.Items[2].Extras[2][2] = GetKeySC('P'), 'DBFZ H -> P')
    copy := Profiles.Copy(store.Items[2])
    copy.Id := 3, copy.Name := 'Tekken'
    copy.Extras.Push([GetKeySC('J'), GetKeySC('P')])
    items := store.Items.Clone(), items.Push(copy)
    store.Save(items, 3)
    loaded := Profiles(path)
    Assert(loaded.Active = 3 && loaded.Items[3].Name = 'Tekken', 'Remember active profile')
    copy.Extras.Push([GetKeySC('H'), GetKeySC('K')])
    failed := false
    try store.Save(items, 3)
    catch
        failed := true
    Assert(failed && Profiles(path).Items[3].Extras.Length = 3, 'Duplicate source must not overwrite saved data')
    copy := Profiles.Copy(store.Items[1]), copy.Name := 'default', copy.Id := 4
    failed := false
    try Profiles.Validate([store.Items[1], copy], 1)
    catch
        failed := true
    Assert(failed, 'Duplicate name rejected')
    IniWrite('invalid', path, 'Profile1', 'up')
    failed := false
    try Profiles(path)
    catch
        failed := true
    Assert(failed, 'Corrupt file must not be replaced silently')
    FileAppend('PASS profile store: migration, clone, persistence, validation, corrupt data`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
} finally {
    if FileExist(path)
        FileDelete(path)
}
ExitApp(0)
