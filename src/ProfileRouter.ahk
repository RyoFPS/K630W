class ProfileRouter {
    __New(profile, mode, emit) {
        Profiles.Validate([profile], profile.Id)
        this.Profile := Profiles.Copy(profile)
        this.Emit := emit
        this.Sources := Map(), this.Down := Map(), this.Owners := Map()
        for direction, pair in profile.Directions
            this.Sources[pair[1]] := {Direction: direction, Output: pair[2]}
        for pair in profile.Extras
            this.Sources[pair[1]] := {Direction: '', Output: pair[2]}
        outputs := Map()
        for source, route in this.Sources
            outputs[route.Output] := true
        for code in outputs
            if !this.Sources.Has(code)
                this.Sources[code] := {Direction: '', Output: code}
        this.Engine := Socd(mode, ObjBindMethod(this, 'Direction'))
    }
    Key(code, state) {
        if state {
            if this.Down.Has(code)
                return
            this.Down[code] := true
        } else {
            if !this.Down.Has(code)
                return
            this.Down.Delete(code)
        }
        route := this.Sources[code]
        if route.Direction != ''
            this.Engine.SetKey(route.Direction, state)
        else
            this.Owner(route.Output, 'key:' code, state)
    }
    Direction(direction, state) {
        this.Owner(this.Profile.Directions[direction][2], 'dir:' direction, state)
    }
    Owner(code, source, state) {
        if state {
            if !this.Owners.Has(code)
                this.Owners[code] := Map()
            owners := this.Owners[code], wasDown := owners.Count > 0
            owners[source] := true
            if !wasDown
                this.Emit.Call(code, 1)
        } else if this.Owners.Has(code) && this.Owners[code].Has(source) {
            owners := this.Owners[code]
            if owners.Count = 1 {
                this.Emit.Call(code, 0)
                this.Owners.Delete(code)
            } else
                owners.Delete(source)
        }
    }
    ReleaseAll() {
        failure := ''
        try this.Engine.ReleaseAll()
        catch as err
            failure := err.Message
        codes := []
        for code in this.Owners
            codes.Push(code)
        for code in codes {
            try {
                this.Emit.Call(code, 0)
                this.Owners.Delete(code)
            }
            catch as err
                failure := err.Message
        }
        this.Down.Clear(), this.Engine.Held.Clear(), this.Engine.Output.Clear()
        if this.Owners.Count
            throw Error(failure)
    }
}
