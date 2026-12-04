#Requires AutoHotkey v2.0
#Include ..\src\Socd.ahk
count := 0
Assert(value, message) {
    global count
    count++
    if !value
        throw Error(message)
}
try {
    for mode in ['Last Input Priority', 'Neutral', 'First Input Priority', 'Up Priority'] {
        for pair in [['left', 'right'], ['up', 'down']] {
            for reverse in [false, true] {
                a := pair[reverse ? 2 : 1], b := pair[reverse ? 1 : 2]
                events := []
                s := Socd(mode, (key, state) => events.Push([key, state]))
                s.SetKey(a, 1)
                Assert(s.Output.Has(a), 'Single direction')
                s.SetKey(b, 1)
                winner := mode = 'Last Input Priority' ? b : mode = 'First Input Priority' ? a : mode = 'Up Priority' && pair[1] = 'up' ? 'up' : ''
                Assert(s.Output.Count = (winner = '' ? 0 : 1), 'Opposite count: ' mode)
                Assert(winner = '' || s.Output.Has(winner), 'Winner: ' mode)
                n := events.Length
                s.SetKey(a, 1)
                Assert(events.Length = n, 'Repeat must not change priority')
                s.SetKey(b, 0)
                Assert(s.Output.Count = 1 && s.Output.Has(a), 'Remaining direction restored')
                s.ReleaseAll()
                Assert(s.Output.Count = 0 && s.Held.Count = 0, 'Cleanup')
            }
        }
    }
    events := []
    s := Socd('Last Input Priority', (key, state) => events.Push([key, state]))
    s.SetKey('left', 1), s.SetKey('right', 1)
    Assert(events[2][1] = 'left' && events[2][2] = 0 && events[3][1] = 'right' && events[3][2] = 1, 'Release before opposing press')
    s.SetKey('right', 0)
    Assert(s.Output.Has('left'), 'Release winner restores loser')
    s.SetKey('down', 1)
    Assert(s.Output.Count = 2, 'Diagonal')
    s.SetKey('right', 1)
    s.SetMode('First Input Priority')
    Assert(s.Output.Has('left') && s.Output.Has('down'), 'Change mode while held')
    s.SetMode('Neutral')
    Assert(s.Output.Count = 1 && s.Output.Has('down'), 'Neutral while held')
    s.ReleaseAll()
    Assert(events[events.Length][2] = 0, 'Exit releases outputs')
    try {
        s.SetMode('invalid')
        throw Error('Invalid mode accepted')
    } catch ValueError {
        Assert(true, 'Invalid mode rejected')
    }
    FileAppend('PASS ' count ' assertions`n', '*')
} catch as err {
    FileAppend('FAIL ' err.Message ' at ' err.Line '`n', '*')
    ExitApp(1)
}
ExitApp(0)
