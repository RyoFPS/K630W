#Requires AutoHotkey v2.0
#SingleInstance Ignore
#Include Socd.ahk
#Include Settings.ahk
#Include InputViewer.ahk
#Include Lib\AutoHotInterception.ahk
SetWorkingDir(A_ScriptDir)
if A_Args.Length && A_Args[1] = '/smoke' {
    check := Socd('Neutral', (key, state) => 0)
    check.SetKey('left', 1)
    check.ReleaseAll()
    FileAppend('PASS executable smoke`n', '*')
    ExitApp(0)
}
if A_Args.Length && A_Args[1] = '/diagnose' {
    ahi := AutoHotInterception()
    devices := ahi.GetDeviceList()
    FileAppend('PASS DLL load; devices=' devices.Count '`n', '*')
    ExitApp(0)
}
if A_IsCompiled || A_LineFile = A_ScriptFullPath {
    Persistent()
    App := RemapApp()
}

class RemapApp {
    Inputs := Map('up', 0x12, 'left', 0x1F, 'down', 0x20, 'right', 0x21)
    Outputs := Map('up', 0x11, 'left', 0x1E, 'down', 0x1F, 'right', 0x20)
    Target := 0
    Stopping := false
    NumberHeld := false
    SetupIds := []
    Subscribed := []
    __New() {
        OnExit(ObjBindMethod(this, 'Cleanup'))
        try {
            this.Settings := Settings(A_ScriptDir '\settings.ini')
            if RegRead('HKLM\SYSTEM\CurrentControlSet\Services\keyboard', 'Type', 0) != 1 {
                MsgBox('Driver Interception belum terpasang. Jalankan Install Driver.cmd, restart Windows, lalu buka aplikasi lagi.', 'K630W Remap', 'Icon!')
                ExitApp()
            }
            this.AHI := AutoHotInterception()
            this.Devices := this.AHI.GetDeviceList()
            this.Engine := Socd(this.Settings.Mode, ObjBindMethod(this, 'Emit'))
            this.Viewer := InputViewer(ObjBindMethod(this, 'HideViewer'))
            this.BuildMenu()
            if !(A_Args.Length && A_Args[1] = '/setup') && this.Settings.Handle != '' {
                matches := []
                for id, dev in this.Devices
                    if !dev.IsMouse && dev.Handle = this.Settings.Handle
                        matches.Push(id)
                if matches.Length != 1 {
                    MsgBox('K630W yang tersimpan tidak ditemukan secara unik. Colok kembali keyboard dan buka ulang aplikasi. Untuk memilih ulang, jalankan Pilih Keyboard.cmd.', 'K630W Remap', 'Icon!')
                    ExitApp()
                }
                this.StartRemap(matches[1])
            } else
                this.Setup()
        } catch as err {
            MsgBox('Remap tidak dapat diaktifkan.`n`n' err.Message, 'K630W Remap', 'Iconx')
            ExitApp(1)
        }
    }
    BuildMenu() {
        this.SocdMenu := Menu()
        for mode in Socd.Modes
            this.SocdMenu.Add(mode, ObjBindMethod(this, 'ChangeMode'))
        A_TrayMenu.Delete()
        A_TrayMenu.Add('SOCD', this.SocdMenu)
        A_TrayMenu.Add('Input Viewer', ObjBindMethod(this, 'ToggleViewer'))
        A_TrayMenu.Add()
        A_TrayMenu.Add('Keluar', (*) => ExitApp())
        this.RefreshMenu()
    }
    RefreshMenu() {
        for mode in Socd.Modes
            this.SocdMenu.Uncheck(mode)
        this.SocdMenu.Check(this.Engine.Mode)
        A_IconTip := 'K630W Remap - ' this.Engine.Mode
    }
    ChangeMode(mode, *) {
        Critical()
        this.Engine.SetMode(mode)
        this.RefreshMenu()
        try this.Settings.SaveMode(mode)
        catch as err
            MsgBox('Mode aktif untuk sesi ini, tetapi gagal disimpan.`n' err.Message, 'K630W Remap', 'Icon!')
    }
    ToggleViewer(*) {
        this.SetViewerEnabled(!this.Viewer.Visible)
    }
    HideViewer(*) {
        this.SetViewerEnabled(false)
    }
    SetViewerEnabled(enabled) {
        Critical()
        this.Viewer.SetVisible(enabled)
        if enabled
            A_TrayMenu.Check('Input Viewer')
        else
            A_TrayMenu.Uncheck('Input Viewer')
        try this.Settings.SaveViewerEnabled(enabled)
        catch as err
            MsgBox('Pilihan viewer berlaku untuk sesi ini, tetapi gagal disimpan.`n' err.Message, 'K630W Remap', 'Icon!')
    }
    Setup() {
        this.Candidate := 0
        this.Window := Gui(, 'Pilih keyboard K630W')
        this.Window.SetFont('s10', 'Segoe UI')
        this.Window.AddText('w510', 'Colok kedua keyboard. Tekan lalu LEPAS tombol S pada K630W yang rusak. Jangan tekan S pada keyboard utama. Input belum diubah selama setup.')
        this.Label := this.Window.AddText('w510 r4', 'Menunggu tombol S dari K630W...')
        this.SaveButton := this.Window.AddButton('Disabled w180', 'Simpan K630W dan aktifkan')
        this.SaveButton.OnEvent('Click', ObjBindMethod(this, 'SaveDevice'))
        this.Window.OnEvent('Close', (*) => ExitApp())
        for id, dev in this.Devices {
            if dev.IsMouse
                continue
            this.AHI.SubscribeKey(id, 0x1F, false, ObjBindMethod(this, 'Identify', id))
            this.SetupIds.Push(id)
        }
        if !this.SetupIds.Length
            throw Error('Tidak ada keyboard dari driver. Restart Windows setelah memasang driver.')
        this.Window.Show()
    }
    Identify(id, state) {
        Critical()
        if this.Stopping || state != 0
            return
        this.Candidate := id
        dev := this.Devices[id]
        this.Label.Text := 'Terdeteksi: VID ' Format('{:04X}', dev.VID) ' / PID ' Format('{:04X}', dev.PID) '`n' dev.Handle '`nJika tadi kamu menekan S di K630W, klik Simpan.'
        this.SaveButton.Enabled := true
    }
    SaveDevice(*) {
        Critical()
        if !this.Candidate
            return
        dev := this.Devices[this.Candidate]
        matches := 0
        for id, entry in this.Devices
            if !entry.IsMouse && entry.Handle = dev.Handle
                matches++
        if matches != 1 {
            MsgBox('Identitas keyboard tidak unik. Lepas perangkat identik lainnya lalu ulangi setup.', 'K630W Remap', 'Icon!')
            return
        }
        try this.Settings.SaveHandle(dev.Handle)
        catch as err {
            MsgBox('Identitas keyboard gagal disimpan.`n' err.Message, 'K630W Remap', 'Iconx')
            return
        }
        this.StopSetup()
        this.Window.Destroy()
        try this.StartRemap(this.Candidate)
        catch as err {
            MsgBox('Remap gagal dimulai.`n' err.Message, 'K630W Remap', 'Iconx')
            ExitApp(1)
        }
    }
    StopSetup() {
        for id in this.SetupIds
            this.AHI.UnsubscribeKey(id, 0x1F)
        this.SetupIds := []
    }
    StartRemap(id) {
        this.Target := id
        for direction, code in this.Inputs {
            this.AHI.SubscribeKey(id, code, true, ObjBindMethod(this, 'KeyEvent', direction))
            this.Subscribed.Push(code)
        }
        this.AHI.SubscribeKey(id, GetKeySC('2'), true, ObjBindMethod(this, 'NumberEvent'))
        this.Subscribed.Push(GetKeySC('2'))
        if this.Settings.ViewerEnabled
            this.SetViewerEnabled(true)
        TrayTip('ESDF -> WASD dan 2 -> 1 aktif. Klik kanan ikon tray untuk SOCD atau Keluar.', 'K630W Remap')
    }
    KeyEvent(direction, state) {
        Critical()
        if !this.Stopping
            this.Engine.SetKey(direction, state)
    }
    Emit(direction, state) {
        this.AHI.SendKeyEvent(this.Target, this.Outputs[direction], state)
        this.Viewer.SetKey(direction, state)
    }
    NumberEvent(state) {
        Critical()
        if this.Stopping
            return
        this.NumberHeld := state = 1
        this.AHI.SendKeyEvent(this.Target, GetKeySC('1'), state)
        this.Viewer.SetKey('one', state)
    }
    Cleanup(*) {
        Critical()
        this.Stopping := true
        if this.HasOwnProp('Engine') {
            try this.Engine.ReleaseAll()
        }
        if this.HasOwnProp('AHI') {
            if this.NumberHeld {
                try this.AHI.SendKeyEvent(this.Target, GetKeySC('1'), 0)
                this.NumberHeld := false
            }
            try this.StopSetup()
            for code in this.Subscribed {
                try this.AHI.UnsubscribeKey(this.Target, code)
            }
        }
        if this.HasOwnProp('Viewer')
            this.Viewer.Destroy()
    }
}
