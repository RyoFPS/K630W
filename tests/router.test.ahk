#Requires AutoHotkey v2.0
#Include ..\src\Socd.ahk
#Include ..\src\Profiles.ahk
#Include ..\src\ProfileRouter.ahk
Assert(value, message) {
    if !value
        throw Error(message)
}
class FlakyOutput {
    FailUp := true
    Events := []
    Send(code, state) {
        if !state && this.FailUp {
            this.FailUp := false
            throw Error('Transient key-up failure')
        }
        this.Events.Push([code, state])
    }
}
try {
    p := Profiles.Default()
    p.Extras.Push([GetKeySC('H'), GetKeySC('P')])
    p.Extras.Push([GetKeySC('J'), GetKeySC('P')])
    events := []
    r := ProfileRouter(p, 'Neutral', (code, state) => events.Push([code, state]))
    h := GetKeySC('H'), j := GetKeySC('J'), keyP := GetKeySC('P')
    Assert(r.Sources.Has(keyP), 'Native P must be captured as passthrough')
    r.Key(h, 1), r.Key(keyP, 1), r.Key(j, 1), r.Key(h, 1)
    Assert(events.Length = 1 && events[1][1] = keyP, 'Shared output emits single down; repeats do not add owners')
    r.Key(h, 0), r.Key(keyP, 0)
    Assert(events.Length = 1, 'P stays down while J held')
    r.Key(j, 0)
    Assert(events.Length = 2 && events[2][2] = 0, 'Last source releases P')
    r.Key(keyP, 1), r.Key(h, 1), r.Key(keyP, 0)
    Assert(events.Length = 3, 'Reverse order keeps output held')
    r.ReleaseAll()
    Assert(events[events.Length][2] = 0 && !r.Down.Count && !r.Owners.Count, 'Cleanup all sources')
    p.Extras.Push([keyP, GetKeySC('K')])
    r := ProfileRouter(p, 'Neutral', (code, state) => events.Push([code, state]))
    r.Key(h, 1)
    Assert(events[events.Length][1] = keyP, 'H -> P must not chain to K')
    r.Key(keyP, 1)
    Assert(events[events.Length][1] = GetKeySC('K'), 'Physical P -> K')
    r.ReleaseAll()
    r.Key(GetKeySC('Space'), 1), r.Key(GetKeySC('D'), 1)
    Assert(!r.Engine.Output.Count, 'Neutral SOCD remains')
    r.Engine.SetMode('Up Priority')
    Assert(r.Engine.Output.Has('up'), 'Global mode can change without new router')
    r.ReleaseAll()
    output := FlakyOutput()
    r := ProfileRouter(Profiles.Default(), 'Neutral', ObjBindMethod(output, 'Send'))
    r.Key(GetKeySC('Space'), 1)
    r.ReleaseAll()
    Assert(output.Events.Length = 2 && output.Events[2][2] = 0 && !r.Owners.Count, 'Cleanup must retry transient failed direction release')
    FileAppend('PASS profile router: shared native/remap outputs, repeats, reverse release, no chain, SOCD, cleanup`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
}
ExitApp(0)
