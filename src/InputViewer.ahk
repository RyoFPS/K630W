class InputViewer {
    Visible := false
    WasShown := false
    __New(onClose) {
        this.OnClose := onClose
        this.States := Map('up', false, 'left', false, 'down', false, 'right', false, 'one', false)
        this.Labels := Map('up', 'W', 'left', 'A', 'down', 'S', 'right', 'D', 'one', '1')
        this.Cells := Map()
        this.Window := Gui('+AlwaysOnTop +ToolWindow -MaximizeBox -MinimizeBox +E0x08000000', 'K630W Input Viewer')
        this.Window.BackColor := '20242B'
        this.Window.SetFont('s14 bold cAEB8C7', 'Segoe UI')
        for key, position in Map('up', [82, 12], 'left', [12, 78], 'down', [82, 78], 'right', [152, 78], 'one', [236, 78]) {
            this.Cells[key] := this.Window.AddText('x' position[1] ' y' position[2] ' w62 h58 Center', this.Labels[key] '`n-')
        }
        this.Window.SetFont('s9 norm cAEB8C7', 'Segoe UI')
        this.Window.AddText('x12 y150 w286 Center', 'Output setelah SOCD | Hijau / [ON] = aktif')
        this.Window.OnEvent('Close', ObjBindMethod(this, 'Close'))
    }
    SetKey(key, state) {
        if this.States[key] = !!state
            return
        this.States[key] := !!state
        if this.Visible
            this.Paint(key)
    }
    Paint(key) {
        active := this.States[key]
        this.Cells[key].Text := this.Labels[key] '`n' (active ? '[ON]' : '-')
        this.Cells[key].SetFont(active ? 'c4ADE80' : 'cAEB8C7')
    }
    SetVisible(enabled) {
        this.Visible := !!enabled
        if this.Visible {
            for key in this.States
                this.Paint(key)
            this.Window.Show(this.WasShown ? 'NA' : 'NA x20 y80 w310 h176')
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
