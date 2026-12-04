# K630W Remap

Aplikasi Windows x64: ESDF pada satu K630W menjadi WASD, serta tombol fisik 2 menjadi 1. Keyboard lain tidak diberi remap. Jalankan manual; tidak ada autostart, combo, atau turbo.

## Penggunaan

1. Driver Interception sudah dipasang pada PC ini. **Restart Windows sekali sebelum memakai aplikasi.** Untuk PC lain, jalankan `dist/Install Driver.cmd`, setujui UAC, lalu restart.
2. Colok K630W dan keyboard utama. Buka `dist/K630W Remap.exe`.
3. Pada setup pertama, tekan lalu **lepas S pada K630W**, bukan keyboard utama. Pastikan itulah keyboard yang kamu tekan sebelum klik **Simpan K630W dan aktifkan**. Jangan menahan ESDF saat aktivasi.
4. Setelah setup, aplikasi masuk tray dekat jam Windows. Klik kanan ikon untuk memilih **SOCD** atau **Keluar**. Windows mungkin menyembunyikan ikon di tombol panah tray.
5. Mode terakhir dan identitas keyboard disimpan di `settings.ini` di samping EXE. Neutral hanya default pertama kali atau jika nilai tersimpan tidak valid.

## Input Viewer

Klik kanan ikon tray lalu **Input Viewer** untuk menampilkan atau menyembunyikan jendela kecil. Centang berarti aktif; pilihan ini disimpan untuk pembukaan berikutnya. Default pertama kali nonaktif.

Viewer menampilkan output W/A/S/D **setelah SOCD**, serta angka 1 dari tombol fisik 2. Hijau dan `[ON]` berarti aktif. Pindahkan jendela lewat judulnya; munculnya jendela tidak mengambil fokus aplikasi lain. Tombol X menyembunyikan viewer tanpa menghentikan remap. Input tetap dilacak saat tersembunyi.

Viewer hanya menunjukkan output yang dikelola remapper, bukan bukti bahwa game menerimanya. Gunakan windowed/borderless bila viewer tidak terlihat di fullscreen eksklusif. Posisi jendela bertahan selama sesi berjalan, tidak disimpan setelah aplikasi ditutup.

| Tombol K630W | Output |
|---|---|
| E | W / atas |
| S | A / kiri |
| D | S / bawah |
| F | D / kanan |
| 2 | 1 |

| Mode SOCD | Kiri + kanan | Atas + bawah |
|---|---|---|
| Last Input Priority | Terakhir ditekan | Terakhir ditekan |
| Neutral | Netral | Netral |
| First Input Priority | Pertama ditekan | Pertama ditekan |
| Up Priority | Netral | Atas |

Ketika satu tombol dilepas, arah tersisa kembali aktif. Pilihan SOCD langsung diterapkan walaupun arah sedang ditahan. SOCD hanya berlaku untuk ESDF; remap 2 menjadi 1 mengikuti tekan/lepas aslinya. Tombol lainnya tidak berubah.

## Batasan

- Mapping berlaku juga di Notepad dan aplikasi lain selama program aktif. Klik **Keluar** untuk memulihkan input asli; tombol fisik rusak tetap rusak.
- Game menerima hasil input kedua keyboard, bukan dua controller terpisah. Hindari mengendalikan arah dari kedua keyboard bersamaan: status tombol Windows/game bisa saling memengaruhi.
- Lepaskan tombol arah sebelum mengaktifkan remap. Setelah mencabut/mencolok keyboard, keluar lalu buka kembali EXE. Untuk memilih ulang perangkat, tutup aplikasi dari tray, lalu jalankan `Pilih Keyboard.cmd`.
- Keluar normal melepas output yang ditahan. Mematikan paksa lewat Task Manager atau crash tidak menjamin cleanup.
- Simpan seluruh isi `dist` dalam folder yang bisa ditulis. EXE mengekstrak DLL ke `Lib`; konfigurasi juga ditulis di folder tersebut.
- Bila driver tidak bisa aktif, periksa log instalasi dan restart. Aplikasi tidak mengubah pengaturan keamanan Windows. Kompatibilitas dengan masing-masing game/anti-cheat belum diuji.
- Untuk menghapus driver, keluar dari aplikasi, jalankan `Uninstall Driver.cmd`, lalu restart. Ini menghapus driver Interception bersama, sehingga aplikasi lain yang memakainya juga terpengaruh.

## Build dan tes

Jalankan PowerShell dari root proyek:

```powershell
.\tools\setup.ps1
.\tools\build.ps1
.\tools\verify.ps1
```

Runtime portable dan compiler disimpan dalam `.tools`, tanpa pemasangan AutoHotkey global. Source vendor pada `src/Lib` disalin dari rilis resmi saat build; jangan diedit. Dependensi: AutoHotkey 2.0.33, AutoHotInterception 0.9.2, Interception 1.0.1, Ahk2Exe 1.1.37.02a2.

Tes otomatis menjalankan source SOCD dan settings serta executable smoke. Tes tersebut tidak membuktikan input hardware atau game. Pengujian fisik setelah restart: pastikan ESDF menghasilkan WASD di Notepad, keyboard utama normal, setiap mode SOCD benar, diagonal dan arah + serangan berfungsi di game, lalu Keluar mengembalikan ESDF asli. Buka kembali dan pastikan pilihan SOCD tetap tersimpan.

## Sumber dan lisensi

- AutoHotInterception: https://github.com/evilC/AutoHotInterception (MIT)
- AutoHotkey: https://github.com/AutoHotkey/AutoHotkey (GPL)
- Interception: https://github.com/oblitum/Interception (lisensi penggunaan nonkomersial LGPL; penggunaan komersial perlu meninjau lisensi vendor)
- Ahk2Exe (alat build): https://github.com/AutoHotkey/Ahk2Exe

Lisensi runtime tersedia dalam `dist/licenses`. Source aplikasi disertakan di `src`; source upstream tersedia melalui tautan di atas.
