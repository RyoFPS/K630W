class Profiles {
    static Directions := ['up', 'left', 'down', 'right']
    static Keys() {
        static keys := Map()
        if !keys.Count {
            names := StrSplit('Space,Enter,Escape,Tab,Backspace,Up,Down,Left,Right,Home,End,PgUp,PgDn,Insert,Delete,LShift,RShift,LControl,RControl,LAlt,RAlt,CapsLock,Minus,Equal', ',')
            names.Push('-', '=', '[', ']', ';', "'", '\', ',', '.', '/', Chr(96))
            Loop 26
                names.Push(Chr(64 + A_Index))
            Loop 10
                names.Push(String(A_Index - 1))
            Loop 12
                names.Push('F' A_Index)
            for name in names {
                code := GetKeySC(name)
                if code
                    keys[code] := name
            }
        }
        return keys
    }
    static Default() {
        return {Id: 1, Name: 'Default', Directions: Map('up', [0x39, 0x11], 'left', [0x1F, 0x1E], 'down', [0x20, 0x1F], 'right', [0x21, 0x20]), Extras: [[0x03, 0x02]]}
    }
    static Copy(profile) {
        directions := Map(), extras := []
        for direction, pair in profile.Directions
            directions[direction] := pair.Clone()
        for pair in profile.Extras
            extras.Push(pair.Clone())
        return {Id: profile.Id, Name: profile.Name, Directions: directions, Extras: extras}
    }
    static Validate(items, active) {
        if !items.Length || items.Length > 100
            throw ValueError('Jumlah profil tidak valid (1-100).')
        names := Map(), ids := Map()
        for profile in items {
            if !IsInteger(profile.Id) || profile.Id < 1 || ids.Has(profile.Id)
                throw ValueError('ID profil tidak valid.')
            ids[profile.Id] := true
            name := Trim(profile.Name)
            if name = '' || StrLen(name) > 64 || RegExMatch(name, '[\r\n\[\]="' "'" ']') || names.Has(StrLower(name))
                throw ValueError('Nama profil harus unik, 1-64 karakter, tanpa tanda kutip, kurung siku atau tanda sama dengan.')
            names[StrLower(name)] := true
            seen := Map()
            for direction in this.Directions {
                if !profile.Directions.Has(direction)
                    throw ValueError('Keempat arah wajib diisi.')
                this.ValidatePair(profile.Directions[direction], seen)
            }
            if profile.Extras.Length > 200
                throw ValueError('Terlalu banyak mapping.')
            for pair in profile.Extras
                this.ValidatePair(pair, seen)
        }
        if !ids.Has(active)
            throw ValueError('Profil aktif tidak ditemukan.')
    }
    static ValidatePair(pair, seen) {
        if pair.Length != 2 || !this.Keys().Has(pair[1]) || !this.Keys().Has(pair[2])
            throw ValueError('Pilih tombol fisik dan output yang valid.')
        if seen.Has(pair[1])
            throw ValueError('Satu tombol fisik tidak boleh dipakai dua kali dalam satu profil.')
        seen[pair[1]] := true
    }
    __New(path) {
        this.Path := path
        if !FileExist(path) {
            base := Profiles.Default(), dbfz := Profiles.Copy(base)
            dbfz.Id := 2, dbfz.Name := 'DBFZ'
            dbfz.Extras.Push([GetKeySC('H'), GetKeySC('P')])
            this.Save([base, dbfz], 1)
            return
        }
        count := Integer(IniRead(path, 'Profiles', 'Count'))
        if count < 1 || count > 100
            throw ValueError('File profil tidak valid. Data lama tidak diubah.')
        items := []
        Loop count {
            section := 'Profile' A_Index
            p := {Id: Integer(IniRead(path, section, 'Id')), Name: IniRead(path, section, 'Name'), Directions: Map(), Extras: []}
            for direction in Profiles.Directions
                p.Directions[direction] := this.ReadPair(section, direction)
            extraCount := Integer(IniRead(path, section, 'ExtraCount'))
            if extraCount < 0 || extraCount > 200
                throw ValueError('Jumlah mapping tidak valid.')
            Loop extraCount
                p.Extras.Push(this.ReadPair(section, 'Extra' A_Index))
            items.Push(p)
        }
        active := Integer(IniRead(path, 'Profiles', 'Active'))
        Profiles.Validate(items, active)
        this.Items := items, this.Active := active
    }
    ReadPair(section, key) {
        parts := StrSplit(IniRead(this.Path, section, key), ',')
        if parts.Length != 2
            throw ValueError('Mapping dalam file profil tidak valid.')
        return [Integer(parts[1]), Integer(parts[2])]
    }
    Get(id) {
        for p in this.Items
            if p.Id = id
                return p
        throw ValueError('Profil tidak ditemukan.')
    }
    Save(items, active) {
        Profiles.Validate(items, active)
        temp := this.Path '.' DllCall('GetCurrentProcessId') '.tmp'
        try {
            if FileExist(temp)
                FileDelete(temp)
            IniWrite(items.Length, temp, 'Profiles', 'Count')
            IniWrite(active, temp, 'Profiles', 'Active')
            for index, p in items {
                section := 'Profile' index
                IniWrite(p.Id, temp, section, 'Id')
                IniWrite(Trim(p.Name), temp, section, 'Name')
                for direction in Profiles.Directions {
                    pair := p.Directions[direction]
                    IniWrite(pair[1] ',' pair[2], temp, section, direction)
                }
                IniWrite(p.Extras.Length, temp, section, 'ExtraCount')
                for n, pair in p.Extras
                    IniWrite(pair[1] ',' pair[2], temp, section, 'Extra' n)
            }
            DllCall('WritePrivateProfileStringW', 'ptr', 0, 'ptr', 0, 'ptr', 0, 'str', temp)
            FileMove(temp, this.Path, 1)
        } finally {
            if FileExist(temp)
                FileDelete(temp)
        }
        this.Items := []
        for p in items
            this.Items.Push(Profiles.Copy(p))
        this.Active := active
    }
}
