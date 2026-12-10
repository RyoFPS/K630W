class InputViewer {
    Visible := false
    WasShown := false
    __New(onClose) {
        this.OnClose := onClose
        this.Cells := Map()
        this.Window := Gui('+AlwaysOnTop +ToolWindow -MaximizeBox -MinimizeBox +E0x08000000', 'K630W Input Viewer')
        this.Window.BackColor := '20242B'
        this.Window.SetFont('s14 bold cAEB8C7', 'Segoe UI')
        for key, position in Map('up', [82, 12], 'left', [12, 78], 'down', [82, 78], 'right', [152, 78]) {
            this.Cells[key] := this.Window.AddText('x' position[1] ' y' position[2] ' w62 h58 Center')
        }
        this.Window.SetFont('s9 norm cAEB8C7', 'Segoe UI')
        this.Extras := this.Window.AddListView('x12 y145 w286 r4 -Multi', ['Output tambahan', 'Status'])
        this.Extras.ModifyCol(1, 180), this.Extras.ModifyCol(2, 85)
        this.Window.AddText('x12 y250 w286 Center', 'Output setelah SOCD | [ON] = aktif')
        this.Window.OnEvent('Close', ObjBindMethod(this, 'Close'))
        this.Configure(Profiles.Default())
    }
    Configure(profile) {
        this.States := Map(), this.Labels := Map(), this.Codes := Map(), this.Rows := Map()
        this.Extras.Delete()
        outputs := Map()
        for direction, pair in profile.Directions {
            this.Codes[direction] := pair[2]
            this.Labels[direction] := Profiles.Keys()[pair[2]]
            this.States[direction] := false
            outputs[pair[2]] := true
        }
        for pair in profile.Extras {
            if outputs.Has(pair[2])
                continue
            outputs[pair[2]] := true
            key := 'extra:' pair[2]
            this.Codes[key] := pair[2], this.States[key] := false
            this.Rows[key] := this.Extras.Add('', Profiles.Keys()[pair[2]], '-')
        }
        this.Window.Title := 'K630W - ' profile.Name
        for key in this.States
            this.Paint(key)
    }
    SetOutput(code, state) {
        for key, output in this.Codes {
            if output != code || this.States[key] = !!state
                continue
            this.States[key] := !!state
            if this.Visible
                this.Paint(key)
        }
    }
    Paint(key) {
        if this.Cells.Has(key) {
            this.Cells[key].Text := this.Labels[key] '`n' (this.States[key] ? '[ON]' : '-')
            this.Cells[key].SetFont(this.States[key] ? 'c4ADE80' : 'cAEB8C7')
        } else
            this.Extras.Modify(this.Rows[key], 'Col2', this.States[key] ? '[ON]' : '-')
    }
    SetVisible(enabled) {
        this.Visible := !!enabled
        if this.Visible {
            for key in this.States
                this.Paint(key)
            this.Window.Show(this.WasShown ? 'NA' : 'NA x20 y80 w310 h280')
            this.WasShown := true
        } else
            this.Window.Hide()
    }
    Close(*) {
        this.OnClose.Call()
        return true
    }
    Destroy() {
        this.Window.Destroy()
        this.Visible := false
    }
}
