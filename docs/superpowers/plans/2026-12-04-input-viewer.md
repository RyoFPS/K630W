# Input Viewer Implementation Plan

Goal: viewer native kecil, toggle tray tersimpan, tanpa mengubah input remap.

Architecture: InputViewer.ahk menangani GUI dan status output. Main mengirim perubahan hanya setelah SendKeyEvent. Settings menyimpan flag Viewer/Enabled. Tidak ada dependency baru.

Spec: ../specs/2026-12-04-input-viewer-design.md

- [x] Tes gagal dahulu untuk setting aktif/nonaktif, pemulihan nilai, viewer mengikuti SOCD, angka 1, hide/show dan focus.
- [x] Implementasi viewer native serta integrasi tray, close, settings, cleanup.
- [x] Jalankan seluruh tes; review perubahan; tutup aplikasi lama normal, build ulang, uji EXE, lalu buka kembali.

Default: nonaktif sampai pengguna mencentang Input Viewer. GUI tidak menjamin tampil di atas fullscreen eksklusif. Tidak ada perubahan binding, identitas perangkat, atau mode SOCD.

Review independen: tidak ada temuan penting. Seluruh suite lulus. Screenshot visual terhalang native pipe Computer Use tidak tersedia; GUI state dan no-focus-steal diperiksa lewat tes native. Game belum diuji.
