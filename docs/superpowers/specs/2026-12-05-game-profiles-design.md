# Profil game K630W

Status: disetujui pengguna dan diimplementasikan. Pendekatan dipilih pengguna: jendela pengaturan, bukan mengedit file konfigurasi manual.

## Tujuan

Pengguna dapat menambah profil game, mengatur mapping khususnya, lalu memilih profil lewat klik kanan tray tanpa mengubah binding di game. Semua remap tetap hanya berlaku pada K630W yang sudah dikalibrasi. Satu pilihan SOCD berlaku untuk seluruh profil; preferensi viewer juga tetap global.

## Pendekatan

- Jendela pengaturan dipilih karena pengguna ingin menambah profil dan mapping sendiri dengan mudah.
- Mengedit file konfigurasi langsung lebih kecil implementasinya, tetapi tidak dipilih pengguna.
- Pergantian profil manual melalui tray; tidak ada deteksi executable game atau autostart.

## Penggunaan dan default yang diusulkan

- Tray menambahkan submenu **Profil Game** dengan centang profil aktif serta menu **Pengaturan Profil...**. Profil terakhir dipakai lagi saat aplikasi dibuka.
- Jendela pengaturan memiliki pilihan profil, tombol **Tambah Profil**, nama profil baru, empat baris arah (atas/kiri/bawah/kanan), dan daftar mapping tambahan. Setiap baris memiliki tombol fisik dan tombol output. Mapping tambahan bisa ditambah, diedit, atau dihapus.
- Profil baru menyalin profil yang dipilih. Nama wajib terisi dan unik tanpa membedakan huruf besar/kecil. Tidak ada fitur rename/hapus profil di versi pertama.
- **Simpan dan Terapkan** memvalidasi seluruh profil, menyimpan, lalu mengaktifkannya. **Batal** atau X membuang perubahan yang belum disimpan. Jika ada perubahan belum disimpan saat mengganti pilihan profil di editor, minta pengguna menyimpan atau membuangnya dahulu.
- Pilihan tombol menggunakan daftar tombol keyboard biasa; tidak ada makro, kombinasi shortcut, Fn, atau mouse. Satu tombol fisik hanya punya satu fungsi dalam profil. Output yang sama untuk beberapa tombol fisik diperbolehkan.
- Profil **Default** memuat kondisi sekarang: Space -> W, S -> A, D -> S, F -> D, dan 2 -> 1; E tetap normal.
- Pada inisialisasi pertama, buat juga **DBFZ** sebagai salinan Default dengan tambahan **H -> P**. Jangan menimpa profil yang sudah tersimpan. Default menjadi profil aktif pada migrasi pertama.
- P fisik tetap menghasilkan P di DBFZ. Selama H atau P masih ditahan, output P tetap aktif; melepas salah satunya tidak mematikan output yang masih ditahan oleh lainnya. Mapping tidak berantai.
- Viewer mengikuti label dan output profil aktif setelah SOCD. Arah tetap ditampilkan berdasarkan fungsi, dan mapping tambahan yang aktif dalam profil ikut terlihat. Viewer tetap dapat disembunyikan dari tray.

## Perubahan input dan kompatibilitas

- Pertahankan mesin SOCD yang sudah ada; profil hanya menentukan tombol fisik dan output untuk keempat fungsi arah.
- Kelola status output bersama untuk sumber yang menghasilkan scan code sama. Jika tombol output asli pada K630W juga dapat menghasilkan output tersebut, tangani tombol itu sebagai sumber passthrough agar status tekan/lepasnya tidak saling melepas dengan hasil remap. Ini tetap hanya menangkap keyboard target.
- Saat profil berganti atau diterapkan, lepas output lama, hentikan subscription lama, bersihkan status SOCD/sumber, lalu pasang mapping baru. Jangan mengubah pilihan SOCD global. Tampilkan pesan agar tombol dilepas selama pergantian; jangan menganggap tombol yang sudah ditahan sebagai penekanan baru.
- Validasi dan siapkan mapping sebelum mengganti profil aktif. Jika pemasangan mapping baru gagal, bersihkan pemasangan parsial dan coba pulihkan profil sebelumnya; jika pemulihan gagal, hentikan remap dengan pesan jelas tanpa meninggalkan tombol tertahan.
- Identitas keyboard, mode SOCD, dan preferensi viewer di settings.ini tetap dipertahankan. Simpan kumpulan profil dan profil aktif dalam profiles.ini di samping EXE, memakai ID internal untuk section sehingga nama tampilan tidak menjadi path atau syntax INI.
- Penulisan profil melalui file sementara dan penggantian file setelah berhasil. Jika konfigurasi tidak valid atau gagal ditulis, jangan menimpa konfigurasi lama atau mengaktifkan profil setengah valid. Tampilkan kesalahan; jangan menghapus data pengguna secara diam-diam.

## Bukti penerimaan

- Migrasi tanpa file profil mempertahankan Default serta SOCD, viewer, dan identitas keyboard yang ada. DBFZ tersedia dengan H -> P. Tutup/buka memulihkan profil terakhir.
- Editor dapat membuat profil dari salinan, menambah/mengedit/menghapus mapping tambahan, menyimpan dan menerapkan, serta membatalkan perubahan. Input kosong/tidak dikenal, sumber duplikat, dan nama profil duplikat ditolak sebelum perubahan aktif.
- Pergantian profil hanya mengubah K630W, melepas input yang tertahan, menghapus mapping lama, dan mempertahankan SOCD global serta perilaku Space/S/D/F.
- H -> P, P asli, dua sumber remap ke P, urutan penekanan/pelepasan terbalik, dan pengulangan key-down tidak menyebabkan P terlepas terlalu cepat atau tersangkut.
- Mapping tidak berantai; jika H -> P dan P -> K di profil yang sama, H menghasilkan P dan P fisik menghasilkan K.
- Viewer menyesuaikan profil, termasuk mapping tambahan, dan tidak menghentikan input saat tersembunyi.
- Uji kegagalan penyimpanan, konfigurasi rusak, dan pemasangan subscription parsial. Jalankan suite lama, tes profil/routing baru, build EXE, dan smoke test ketika instance lama sudah ditutup.

## Batasan

H -> P membutuhkan tombol H yang masih mengirim input; software tidak memperbaiki kolom fisik rusak. Tidak menjamin viewer tampil di fullscreen eksklusif atau mengatur keyboard utama saat dimainkan bersamaan. Game langsung masih perlu diuji pengguna.
