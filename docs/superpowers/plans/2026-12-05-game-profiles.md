# Profil game implementation plan

Goal: profil manual melalui tray, editor native, SOCD global, dan output bersama aman.

Spec: ../specs/2026-12-05-game-profiles-design.md (disetujui pengguna).

Architecture: Profiles.ahk memvalidasi dan menyimpan INI secara atomik; ProfileRouter.ahk menghubungkan sumber dengan SOCD dan output bersama; ProfileEditor.ahk mengedit salinan profil; Main memasang subscription, melakukan pergantian dengan rollback, dan memperbarui viewer.

- [x] Tes lalu implementasi model, validasi, migrasi Default/DBFZ, penyimpanan dan profil aktif.
- [x] Tes lalu implementasi routing tanpa chaining, kepemilikan output per sumber, passthrough output asli dan cleanup.
- [x] Editor native untuk profil dan mapping, validasi sebelum simpan, batal tidak menulis; integrasi tray dan viewer dinamis.
- [x] Integrasi subscription transaksional, rollback, update tes lama dan tes kegagalan, build EXE, review, smoke test, mulai ulang remapper.

Default: SOCD dan viewer tetap global; profiles.ini dan temporary file diabaikan Git. Tidak ada rename/hapus profil, deteksi game, shortcut combo, atau dependency baru. Perubahan Spacebar yang belum di-commit dipertahankan.

Review: dua temuan penting diperbaiki dengan regresi RED -> GREEN: monitor nonblocking perangkat target melacak tombol yang belum dipetakan saat pergantian profil; kepemilikan output dipertahankan sampai key-up berhasil dikirim, sehingga cleanup dapat mengulang pelepasan yang gagal. Kegagalan permanen menghentikan remap dan menyimpan pending release untuk cleanup berikutnya.

Validasi akhir: sembilan suite source lulus termasuk 103 assertions SOCD; compiled smoke lulus; DLL load lulus (9 device); aplikasi dibuka kembali. Pemeriksaan game dan screenshot visual tidak dilakukan; editor native dan fokus viewer diperiksa melalui tes GUI tanpa driver input nyata.
