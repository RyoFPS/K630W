class Settings {
    __New(path) {
        this.Path := path
        mode := IniRead(path, 'SOCD', 'Mode', 'Neutral')
        this.Mode := Socd.IsMode(mode) ? mode : 'Neutral'
        this.Handle := IniRead(path, 'Keyboard', 'Handle', '')
        this.ViewerEnabled := IniRead(path, 'Viewer', 'Enabled', '0') = '1'
    }
    SaveMode(mode) {
        IniWrite(mode, this.Path, 'SOCD', 'Mode')
        this.Mode := mode
    }
    SaveHandle(handle) {
        IniWrite(handle, this.Path, 'Keyboard', 'Handle')
        this.Handle := handle
    }
    SaveViewerEnabled(enabled) {
        IniWrite(enabled ? 1 : 0, this.Path, 'Viewer', 'Enabled')
        this.ViewerEnabled := !!enabled
    }
}
