#Include ..\src\Main.ahk
class TestDriver {
    Keys := Map()
    Events := []
    FailCode := 0
    FailAlways := false
    FailUps := 0
    Monitor := 0
    SubscribeKeyboard(id, block, callback) {
        if id != 7 || block
            throw Error('Keyboard monitor must be target-only and nonblocking')
        this.Monitor := callback
    }
    UnsubscribeKeyboard(id) {
        this.Monitor := 0
    }
    SubscribeKey(id, code, block, callback) {
        if id != 7 || !block
            throw Error('Wrong subscription target')
        if this.FailAlways || code = this.FailCode {
            this.FailCode := 0
            throw Error('Simulated subscription failure')
        }
        this.Keys[code] := callback
    }
    UnsubscribeKey(id, code) {
        this.Keys.Delete(code)
    }
    SendKeyEvent(id, code, state) {
        if !state && this.FailUps > 0 {
            this.FailUps--
            throw Error('Simulated key-up failure')
        }
        this.Events.Push([id, code, state])
    }
}
class TestApp extends RemapApp {
    __New() {
        this.TestPath := A_Temp '\k630w-' DllCall('GetCurrentProcessId')
        this.Profiles := Profiles(this.TestPath '-profiles.ini')
        this.Settings := Settings(this.TestPath '-settings.ini')
        this.AHI := TestDriver()
        this.Viewer := InputViewer(ObjBindMethod(this, 'HideViewer'))
        this.StartRemap(7)
        this.BuildMenu()
        TrayTip()
    }
    Press(name, state) {
        code := GetKeySC(name)
        if this.AHI.Keys.Has(code)
            this.AHI.Keys[code].Call(state)
        else
            this.AHI.Monitor.Call(code, state)
    }
    Dispose() {
        this.Cleanup()
        for suffix in ['-profiles.ini', '-settings.ini']
            if FileExist(this.TestPath suffix)
                FileDelete(this.TestPath suffix)
    }
}
Check(value, message) {
    if !value
        throw Error(message)
}
