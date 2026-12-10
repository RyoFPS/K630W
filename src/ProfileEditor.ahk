class ProfileEditor {
    Dirty := false
    __New(app) {
        this.App := app
        this.Items := []
        for p in app.Profiles.Items
            this.Items.Push(Profiles.Copy(p))
        this.Codes := [], names := []
        for code, name in Profiles.Keys()
            this.Codes.Push(code), names.Push(name)
        this.Window := Gui(, 'Pengaturan Profil - K630W')
        this.Window.SetFont('s10', 'Segoe UI')
        this.Window.AddText('xm', 'Profil game')
        this.Choice := this.Window.AddDropDownList('xm w340', [])
        this.Window.AddButton('x+10 w130', 'Tambah Profil').OnEvent('Click', ObjBindMethod(this, 'AddProfile'))
        this.Choice.OnEvent('Change', ObjBindMethod(this, 'SelectProfile'))
        this.Window.AddText('xm y+18 w120', 'Fungsi arah')
        this.Window.AddText('x+10 w150', 'Tombol fisik')
        this.Window.AddText('x+10 w150', 'Output')
        this.DirectionControls := Map()
        labels := Map('up', 'Atas', 'left', 'Kiri', 'down', 'Bawah', 'right', 'Kanan')
        for direction in Profiles.Directions {
            this.Window.AddText('xm y+12 w120', labels[direction])
            source := this.Window.AddDropDownList('x+10 yp-3 w150', names)
            output := this.Window.AddDropDownList('x+10 w150', names)
            source.OnEvent('Change', ObjBindMethod(this, 'MarkDirty'))
            output.OnEvent('Change', ObjBindMethod(this, 'MarkDirty'))
            this.DirectionControls[direction] := [source, output]
        }
        this.Window.AddText('xm y+20', 'Mapping tambahan (pilih tombol lalu klik Tambah / Ubah)')
        this.List := this.Window.AddListView('xm w480 r6 -Multi', ['Tombol fisik', 'Output'])
        this.List.ModifyCol(1, 220), this.List.ModifyCol(2, 220)
        this.List.OnEvent('ItemSelect', ObjBindMethod(this, 'SelectRow'))
        this.ExtraSource := this.Window.AddDropDownList('xm w150 Choose1', names)
        this.ExtraOutput := this.Window.AddDropDownList('x+10 w150 Choose1', names)
        this.Window.AddButton('xm y+10 w120', 'Tambah mapping').OnEvent('Click', ObjBindMethod(this, 'AddRow'))
        this.Window.AddButton('x+10 w120', 'Ubah pilihan').OnEvent('Click', ObjBindMethod(this, 'UpdateRow'))
        this.Window.AddButton('x+10 w120', 'Hapus pilihan').OnEvent('Click', ObjBindMethod(this, 'DeleteRow'))
        this.Window.AddText('xm y+14 w480', 'SOCD tetap global. Lepaskan tombol keyboard sebelum menerapkan profil.')
        this.Window.AddButton('xm y+12 w180 Default', 'Simpan dan Terapkan').OnEvent('Click', ObjBindMethod(this, 'Save'))
        this.Window.AddButton('x+10 w100', 'Batal').OnEvent('Click', ObjBindMethod(this, 'Close'))
        this.Window.OnEvent('Close', ObjBindMethod(this, 'Close'))
        this.FillChoices(app.Profiles.Active)
    }
    FillChoices(id) {
        this.Choice.Delete(), names := [], index := 1
        for n, p in this.Items {
            names.Push(p.Name)
            if p.Id = id
                index := n
        }
        this.Choice.Add(names), this.Choice.Choose(index)
        this.Load(index)
    }
    Load(index) {
        this.Index := index, p := this.Items[index]
        for direction, controls in this.DirectionControls {
            this.ChooseKey(controls[1], p.Directions[direction][1])
            this.ChooseKey(controls[2], p.Directions[direction][2])
        }
        this.List.Delete()
        for pair in p.Extras
            this.List.Add('', Profiles.Keys()[pair[1]], Profiles.Keys()[pair[2]])
        this.Dirty := false
    }
    ChooseKey(control, code) {
        for n, candidate in this.Codes
            if candidate = code {
                control.Choose(n)
                return
            }
    }
    MarkDirty(*) {
        this.Dirty := true
    }
    SelectProfile(*) {
        index := this.Choice.Value
        if this.Dirty {
            answer := MsgBox('Simpan perubahan sebelum pindah profil?`nYes = simpan, No = buang, Cancel = tetap mengedit.', 'Pindah profil', 'YesNoCancel Default3')
            if answer = 'Cancel' {
                this.Choice.Choose(this.Index)
                return
            }
            if answer = 'Yes' {
                try this.SaveCurrent()
                catch as err {
                    this.Choice.Choose(this.Index)
                    MsgBox(err.Message, 'Profil belum disimpan', 'Icon!')
                    return
                }
            }
        }
        id := this.Items[index].Id
        this.Items := []
        for p in this.App.Profiles.Items
            this.Items.Push(Profiles.Copy(p))
        this.FillChoices(id)
    }
    AddProfile(*) {
        if this.Dirty && MsgBox('Buang perubahan yang belum disimpan?', 'Tambah profil', 'YesNo Default2') != 'Yes'
            return
        input := InputBox('Nama game / profil baru:', 'Tambah Profil', 'w320 h130')
        if input.Result != 'OK'
            return
        try this.CreateProfile(input.Value)
        catch as err
            MsgBox(err.Message, 'Profil tidak valid', 'Icon!')
    }
    CreateProfile(name) {
        sourceId := this.Items[this.Index].Id
        base := this.App.Profiles.Get(this.App.Profiles.Active)
        candidate := []
        for item in this.App.Profiles.Items {
            candidate.Push(Profiles.Copy(item))
            if item.Id = sourceId
                base := item
        }
        p := Profiles.Copy(base), p.Name := Trim(name)
        maxId := 0
        for item in candidate
            maxId := Max(maxId, item.Id)
        p.Id := maxId + 1
        candidate.Push(p)
        Profiles.Validate(candidate, p.Id)
        this.Items := candidate
        this.FillChoices(p.Id)
        this.Dirty := true
    }
    SelectRow(control, row, selected) {
        if !selected
            return
        this.ChooseKey(this.ExtraSource, GetKeySC(this.List.GetText(row, 1)))
        this.ChooseKey(this.ExtraOutput, GetKeySC(this.List.GetText(row, 2)))
    }
    AddRow(*) {
        this.List.Add('', Profiles.Keys()[this.Codes[this.ExtraSource.Value]], Profiles.Keys()[this.Codes[this.ExtraOutput.Value]])
        this.Dirty := true
    }
    UpdateRow(*) {
        if row := this.List.GetNext() {
            this.List.Modify(row, '', Profiles.Keys()[this.Codes[this.ExtraSource.Value]], Profiles.Keys()[this.Codes[this.ExtraOutput.Value]])
            this.Dirty := true
        }
    }
    DeleteRow(*) {
        if row := this.List.GetNext() {
            this.List.Delete(row)
            this.Dirty := true
        }
    }
    Collect() {
        p := Profiles.Copy(this.Items[this.Index])
        for direction, controls in this.DirectionControls
            p.Directions[direction] := [this.Codes[controls[1].Value], this.Codes[controls[2].Value]]
        p.Extras := []
        Loop this.List.GetCount()
            p.Extras.Push([GetKeySC(this.List.GetText(A_Index, 1)), GetKeySC(this.List.GetText(A_Index, 2))])
        items := this.Items.Clone(), items[this.Index] := p
        Profiles.Validate(items, p.Id)
        return {Items: items, Active: p.Id}
    }
    Save(*) {
        try {
            this.SaveCurrent()
            this.Close()
        } catch as err
            MsgBox(err.Message, 'Profil belum diterapkan', 'Icon!')
    }
    SaveCurrent() {
        draft := this.Collect()
        this.App.CommitProfiles(draft.Items, draft.Active)
        this.Items := draft.Items
        this.Dirty := false
    }
    Close(*) {
        if this.Dirty && MsgBox('Buang perubahan yang belum disimpan?', 'Tutup pengaturan', 'YesNo Default2') != 'Yes'
            return true
        this.Window.Destroy()
        this.App.Editor := 0
        return true
    }
}
