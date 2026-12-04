class Socd {
    static Modes := ['Last Input Priority', 'Neutral', 'First Input Priority', 'Up Priority']
    __New(mode, emit) {
        this.Held := Map(), this.Output := Map(), this.Sequence := 0
        this.Emit := emit
        this.SetMode(mode)
    }
    SetMode(mode) {
        if !Socd.IsMode(mode)
            throw ValueError('Invalid SOCD mode')
        this.Mode := mode
        this.Update()
    }
    static IsMode(mode) {
        for candidate in this.Modes
            if candidate = mode
                return true
        return false
    }
    SetKey(key, state) {
        if state {
            if this.Held.Has(key)
                return
            this.Held[key] := ++this.Sequence
        } else {
            if !this.Held.Has(key)
                return
            this.Held.Delete(key)
        }
        this.Update()
    }
    Update() {
        wanted := Map()
        for pair in [['left', 'right'], ['up', 'down']] {
            a := pair[1], b := pair[2]
            winner := ''
            if this.Held.Has(a) && this.Held.Has(b) {
                switch this.Mode {
                    case 'Last Input Priority': winner := this.Held[a] > this.Held[b] ? a : b
                    case 'First Input Priority': winner := this.Held[a] < this.Held[b] ? a : b
                    case 'Up Priority': winner := a = 'up' ? a : ''
                }
            } else if this.Held.Has(a)
                winner := a
            else if this.Held.Has(b)
                winner := b
            if winner != ''
                wanted[winner] := true
        }
        for key in this.Output
            if !wanted.Has(key)
                this.Emit.Call(key, 0)
        for key in wanted
            if !this.Output.Has(key)
                this.Emit.Call(key, 1)
        this.Output := wanted
    }
    ReleaseAll() {
        this.Held.Clear()
        this.Update()
    }
}
