#Requires AutoHotkey v2.0
#SingleInstance Ignore
#Include Socd.ahk
#Include Settings.ahk
#Include Profiles.ahk
#Include ProfileRouter.ahk
#Include ProfileEditor.ahk
#Include InputViewer.ahk
#Include Lib\AutoHotInterception.ahk
SetWorkingDir(A_ScriptDir)
if A_Args.Length && A_Args[1] = '/smoke' {
    smokeEngine := Socd('Neutral', (key, state) => 0)
    smokeEngine.SetKey('left', 1)
    smokeEngine.ReleaseAll()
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
    Router := 0
    Editor := 0
    Generation := 0
    Suppressed := Map()
    PhysicalHeld := Map()
    Monitoring := false
    Mode := 'Neutral'
    Target := 0
    Stopping := false
    SetupIds := []
    Subscribed := []
    __New() {
        OnExit(ObjBindMethod(this, 'Cleanup'))
        try {
            this.Settings := Settings(A_ScriptDir '\settings.ini')
            this.Mode := this.Settings.Mode
            this.Profiles := Profiles(A_ScriptDir '\profiles.ini')
            if RegRead('HKLM\SYSTEM\CurrentControlSet\Services\keyboard', 'Type', 0) != 1 {
                MsgBox('Driver Interception belum terpasang. Jalankan Install Driver.cmd, restart Windows, lalu buka aplikasi lagi.', 'K630W Remap', 'Icon!')
                ExitApp()
            }
            this.AHI := AutoHotInterception()
            this.Devices := this.AHI.GetDeviceList()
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
        this.ProfileMenu := Menu()
        for p in this.Profiles.Items {
            this.ProfileMenu.Add(p.Name, ObjBindMethod(this, 'SelectProfile', p.Id))
            if p.Id = this.Profiles.Active
                this.ProfileMenu.Check(p.Name)
        }
        A_TrayMenu.Add('Profil Game', this.ProfileMenu)
        A_TrayMenu.Add('Pengaturan Profil...', ObjBindMethod(this, 'OpenEditor'))
        A_TrayMenu.Add('SOCD', this.SocdMenu)
        A_TrayMenu.Add('Input Viewer', ObjBindMethod(this, 'ToggleViewer'))
        A_TrayMenu.Add()
        A_TrayMenu.Add('Keluar', (*) => ExitApp())
        this.RefreshMenu()
        if this.Viewer.Visible
            A_TrayMenu.Check('Input Viewer')
    }
    RefreshMenu() {
        for mode in Socd.Modes
            this.SocdMenu.Uncheck(mode)
        this.SocdMenu.Check(this.Mode)
        A_IconTip := 'K630W - ' this.Profiles.Get(this.Profiles.Active).Name ' - ' this.Mode
    }
    ChangeMode(mode, *) {
        Critical()
        if IsObject(this.Router)
            this.Router.Engine.SetMode(mode)
        this.Mode := mode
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
        this.AHI.SubscribeKeyboard(id, false, ObjBindMethod(this, 'ObserveKey'))
        this.Monitoring := true
        this.InstallRouting(this.Profiles.Get(this.Profiles.Active))
        if this.Settings.ViewerEnabled
            this.SetViewerEnabled(true)
        TrayTip('Profil ' this.Profiles.Get(this.Profiles.Active).Name ' aktif. Lepaskan tombol sebelum berganti profil.', 'K630W Remap')
    }
    InstallRouting(profile, held := unset) {
        this.Generation++
        this.Router := ProfileRouter(profile, this.Mode, ObjBindMethod(this, 'SendOutput'))
        this.Suppressed := Map()
        if IsSet(held)
            for code in held
                if this.Router.Sources.Has(code)
                    this.Suppressed[code] := true
        this.Viewer.Configure(profile)
        for code in this.Router.Sources {
            this.AHI.SubscribeKey(this.Target, code, true, ObjBindMethod(this, 'KeyEvent', this.Generation, code))
            this.Subscribed.Push(code)
        }
    }
    StopRouting() {
        this.Generation++
        failure := ''
        if IsObject(this.Router) {
            try this.Router.ReleaseAll()
            catch as err
                failure := err.Message
        }
        pending := []
        for code in this.Subscribed {
            try this.AHI.UnsubscribeKey(this.Target, code)
            catch as err {
                failure := err.Message
                pending.Push(code)
            }
        }
        this.Subscribed := pending
        if !IsObject(this.Router) || !this.Router.Owners.Count
            this.Router := 0
        if failure != ''
            throw Error(failure)
    }
    KeyEvent(generation, code, state) {
        Critical()
        if this.Stopping || generation != this.Generation || !IsObject(this.Router)
            return
        this.ObserveKey(code, state)
        if this.Suppressed.Has(code) {
            if !state
                this.Suppressed.Delete(code)
            return
        }
        this.Router.Key(code, state)
    }
    ObserveKey(code, state) {
        Critical()
        if state
            this.PhysicalHeld[code] := true
        else {
            if this.PhysicalHeld.Has(code)
                this.PhysicalHeld.Delete(code)
            if this.Suppressed.Has(code)
                this.Suppressed.Delete(code)
        }
    }
    SendOutput(code, state) {
        this.AHI.SendKeyEvent(this.Target, code, state)
        this.Viewer.SetOutput(code, state)
    }
    SelectProfile(id, *) {
        if IsObject(this.Editor) {
            this.Editor.Window.Show()
            return
        }
        try this.CommitProfiles(this.Profiles.Items, id)
        catch as err
            MsgBox(err.Message, 'Profil gagal diganti', 'Icon!')
    }
    OpenEditor(*) {
        if !IsObject(this.Editor)
            this.Editor := ProfileEditor(this)
        this.Editor.Window.Show()
    }
    CommitProfiles(items, active) {
        Critical()
        Profiles.Validate(items, active)
        old := Profiles.Copy(this.Profiles.Get(this.Profiles.Active))
        held := this.PhysicalHeld.Clone()
        if IsObject(this.Router)
            for code in this.Router.Down
                held[code] := true
        for p in items
            if p.Id = active
                next := p
        try {
            if this.Target {
                this.StopRouting()
                this.InstallRouting(next, held)
            }
            this.Profiles.Save(items, active)
        } catch as err {
            if this.Target {
                try {
                    this.StopRouting()
                    this.InstallRouting(old, held)
                } catch as rollback {
                    this.Stopping := true
                    try this.StopRouting()
                    throw Error('Remap dihentikan karena pemulihan profil gagal. Buka ulang aplikasi.`n' err.Message '`n' rollback.Message)
                }
            }
            throw err
        }
        this.Stopping := false
        this.BuildMenu()
        TrayTip('Profil ' next.Name ' aktif. Lepaskan semua tombol sebelum melanjutkan.', 'K630W Remap')
    }
    Cleanup(*) {
        Critical()
        this.Stopping := true
        if this.HasOwnProp('AHI') {
            try this.StopSetup()
            try this.StopRouting()
            if this.Monitoring {
                try this.AHI.UnsubscribeKeyboard(this.Target)
                this.Monitoring := false
            }
        }
        if IsObject(this.Editor)
            this.Editor.Window.Destroy()
        if this.HasOwnProp('Viewer')
            this.Viewer.Destroy()
    }
}
