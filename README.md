# K630W Remap

Aplikasi Windows x64: Spacebar pada satu K630W menjadi W, S/D/F menjadi A/S/D, serta tombol fisik 2 menjadi 1. E kembali mengirim E. Keyboard lain tidak diberi remap. Jalankan manual; tidak ada autostart, combo, atau turbo.

## Download installer (MVP)

Unduh **K630W-Remap-Setup-0.1.0-x64.exe** dari [GitHub Releases](https://github.com/RyoFPS/K630W/releases/latest). Mendukung Windows 10/11 x64; driver yang disertakan bukan untuk Windows ARM.

1. Jalankan installer. Aplikasi dipasang untuk akun Windows saat ini, default di `%LOCALAPPDATA%\Programs\K630W Remap`, beserta shortcut Start Menu dan uninstaller.
2. Jika Interception belum terpasang, installer menawarkan pemasangan driver. Langkah ini meminta izin administrator (UAC) dan membutuhkan restart Windows. Jika dilewati, jalankan **Install Driver.cmd** di folder instalasi sebelum memakai remapper.
3. Buka **K630W Remap** dari Start Menu, lalu kalibrasi K630W dengan menekan dan melepas S seperti petunjuk aplikasi.

Update pada folder instalasi yang sama mempertahankan `settings.ini` dan `profiles.ini`. Uninstall menghapus aplikasi, tetapi mempertahankan dua file pengaturan tersebut dan driver Interception yang mungkin dipakai aplikasi lain. Driver dapat dihapus terpisah melalui **Uninstall Driver.cmd** sebelum uninstall aplikasi.

Untuk pindah dari versi portable, tutup kedua aplikasi lalu salin `settings.ini` dan `profiles.ini` sendiri dari folder portable ke folder instalasi. Installer tidak menyertakan konfigurasi perangkat/profil pribadi. Paket installer belum ditandatangani dengan sertifikat code signing.

`SHA256SUMS.txt` pada release berisi checksum installer. Bagian berikut juga berlaku untuk penggunaan portable dari folder `dist`.

## Penggunaan

1. Driver Interception sudah dipasang pada PC ini. **Restart Windows sekali sebelum memakai aplikasi.** Untuk PC lain, jalankan `dist/Install Driver.cmd`, setujui UAC, lalu restart.
2. Colok K630W dan keyboard utama. Buka `dist/K630W Remap.exe`.
3. Pada setup pertama, tekan lalu **lepas S pada K630W**, bukan keyboard utama. Pastikan itulah keyboard yang kamu tekan sebelum klik **Simpan K630W dan aktifkan**. Jangan menahan Space/S/D/F saat aktivasi.
4. Setelah setup, aplikasi masuk tray dekat jam Windows. Klik kanan ikon untuk memilih **SOCD** atau **Keluar**. Windows mungkin menyembunyikan ikon di tombol panah tray.
5. Mode terakhir dan identitas keyboard disimpan di `settings.ini` di samping EXE. Neutral hanya default pertama kali atau jika nilai tersimpan tidak valid.

## Profil game dan editor mapping

- Klik kanan tray -> **Profil Game** untuk memilih Default, DBFZ, atau profil yang kamu tambahkan. Profil terakhir otomatis dipakai saat aplikasi dibuka lagi.
- **Default** mempertahankan Space -> W, S -> A, D -> S, F -> D, dan 2 -> 1. **DBFZ** menambahkan H -> P. P fisik tetap menghasilkan P. Jika H dan P ditahan bersama, output P baru dilepas setelah keduanya dilepas.
- Klik **Pengaturan Profil...**, pilih profil, lalu atur tombol fisik dan output untuk empat arah. Untuk mapping tambahan, pilih tombol di bawah tabel dan klik **Tambah mapping**. Untuk mengubah/hapus, pilih baris tabel lalu klik **Ubah pilihan** / **Hapus pilihan**.
- **Tambah Profil** membuat salinan profil tersimpan yang dipilih dengan nama baru. **Simpan dan Terapkan** menyimpan dan langsung mengaktifkan profil; **Batal** / X bisa membuang perubahan yang belum disimpan. Profil belum bisa di-rename atau dihapus pada versi ini.
- **SOCD tetap satu pilihan global**, demikian juga pilihan Input Viewer. Mengganti profil tidak mengubah keduanya. Viewer mengikuti output arah dan mapping tambahan profil aktif.
- Lepaskan semua tombol sebelum berganti profil. Output lama dilepas, dan tombol yang sudah terpantau sedang ditahan menunggu dilepas sebelum aktif pada profil baru. Lepaskan tombol juga sebelum membuka aplikasi pertama kali.
- Data profil ada di `profiles.ini` di samping EXE. Jangan menghapus file ini jika ingin mempertahankan profil. Konfigurasi profil rusak akan ditolak dengan pesan, bukan ditimpa diam-diam; pulihkan file dari backup atau pindahkan file rusak secara manual untuk membuat default baru.
- Satu tombol fisik hanya boleh punya satu fungsi di setiap profil; beberapa tombol fisik boleh menghasilkan output yang sama. Mapping tidak berantai: jika H -> P dan P -> K, H tetap menghasilkan P.
- H -> P hanya bekerja jika H fisik masih mengirim input. Kamu bisa memilih tombol sehat lain lewat editor bila kolom H masih rusak.

## Input Viewer

Klik kanan ikon tray lalu **Input Viewer** untuk menampilkan atau menyembunyikan jendela kecil. Centang berarti aktif; pilihan ini disimpan untuk pembukaan berikutnya. Default pertama kali nonaktif.

Viewer menampilkan output arah **setelah SOCD**, serta daftar output tambahan sesuai profil. Label mengikuti mapping aktif; `[ON]` berarti aktif. Pindahkan jendela lewat judulnya; munculnya jendela tidak mengambil fokus aplikasi lain. Tombol X menyembunyikan viewer tanpa menghentikan remap. Input tetap dilacak saat tersembunyi.

Viewer hanya menunjukkan output yang dikelola remapper, bukan bukti bahwa game menerimanya. Gunakan windowed/borderless bila viewer tidak terlihat di fullscreen eksklusif. Posisi jendela bertahan selama sesi berjalan, tidak disimpan setelah aplikasi ditutup.

| Tombol K630W | Output |
|---|---|
| Spacebar | W / atas |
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

Ketika satu tombol dilepas, arah tersisa kembali aktif. Pilihan SOCD langsung diterapkan walaupun arah sedang ditahan. SOCD hanya berlaku untuk Space/S/D/F; remap 2 menjadi 1 mengikuti tekan/lepas aslinya. Tombol lainnya tidak berubah.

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

Untuk membuat dan memeriksa installer versi 0.1.0 (memerlukan GitHub CLI terautentikasi untuk mengambil compiler resmi):

```powershell
.\tools\setup-installer.ps1
.\tools\build-installer.ps1
.\tools\test-installer.ps1
```

Build installer memakai Inno Setup 7.1.1 di `.tools/inno` dan menghasilkan EXE + SHA256SUMS.txt di `release`. Tes installer menggunakan folder `.tools/installer-test`, tanpa memasang/menghapus driver, serta menolak berjalan jika aplikasi sudah terdaftar sebagai instalasi pengguna. Tutup instance remapper sebelum menjalankan smoke test EXE.

Runtime portable dan compiler disimpan dalam `.tools`, tanpa pemasangan AutoHotkey global. Source vendor pada `src/Lib` disalin dari rilis resmi saat build; jangan diedit. Dependensi: AutoHotkey 2.0.33, AutoHotInterception 0.9.2, Interception 1.0.1, Ahk2Exe 1.1.37.02a2.

Tes otomatis menjalankan source SOCD, settings, mapping dan viewer serta executable smoke. Tes tersebut tidak membuktikan input hardware atau game. Pengujian fisik: pastikan Space/S/D/F menghasilkan W/A/S/D di Notepad, keyboard utama normal, setiap mode SOCD benar, diagonal dan arah + serangan berfungsi di game, lalu Keluar mengembalikan input Space/S/D/F asli. Buka kembali dan pastikan pilihan SOCD tetap tersimpan.

## Sumber dan lisensi

- AutoHotInterception: https://github.com/evilC/AutoHotInterception (MIT)
- AutoHotkey: https://github.com/AutoHotkey/AutoHotkey (GPL)
- Interception: https://github.com/oblitum/Interception (lisensi penggunaan nonkomersial LGPL; penggunaan komersial perlu meninjau lisensi vendor)
- Ahk2Exe (alat build): https://github.com/AutoHotkey/Ahk2Exe

Lisensi runtime tersedia dalam `dist/licenses`. Source aplikasi disertakan di `src`; source upstream tersedia melalui tautan di atas.
