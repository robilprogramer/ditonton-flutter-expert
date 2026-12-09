# Checklist Submission Dicoding — Proyek Akhir (Aplikasi Siap Rilis)

Sumber: modul "Proyek Akhir Kriteria Submission" kelas Menjadi Flutter Developer Expert.

## Kriteria wajib
- [x] CI menjalankan tes otomatis di setiap push (`.github/workflows/ci.yml`).
- [ ] Kode diunggah ke repository GitHub **publik** milik sendiri (tautan dicantumkan di student notes).
- [x] Badge status build ada di README (sesuaikan URL bila nama user/repo berbeda).
- [ ] Screenshot salah satu build CI dilampirkan.
- [x] State management dimigrasikan dari Provider ke BLoC.
- [x] SSL pinning untuk akses API TMDB.
- [x] Integrasi Firebase Analytics & Crashlytics (kode).
- [ ] `android/app/google-services.json` dari project Firebase sendiri sudah dipasang.
- [ ] Screenshot halaman Analytics dan Crashlytics dilampirkan.
- [x] Semua fitur dan pengujian dari submission sebelumnya tetap berjalan.

## Kriteria opsional & saran bintang 5
- [x] Modularisasi: modul `core`, `movie`, `tv_series`.
- [x] Season & episode TV Series.
- [x] Widget test dan integration test.
- [x] Test coverage > 95% (gabungan 99,3%).
- [x] `flutter analyze` tanpa issue, kode diformat `dart format`.

## Verifikasi sebelum dikirim
- [x] `flutter --version` → Flutter stable 3.50.1 (terbaru per 24 Nov 2026).
- [x] `flutter pub get` berhasil.
- [x] `flutter analyze` → No issues found.
- [x] `./test.sh` → semua tes lulus, coverage ≥ 95%.
- [x] `flutter build apk --debug` berhasil.
- [ ] Aplikasi dicoba manual di perangkat/emulator dengan Firebase aktif.
- [ ] Folder `build/` dan `coverage/` (root dan `packages/*`) dihapus sebelum membuat ZIP.
- [ ] ZIP ≤ 25 MB; bila lebih besar, unduh ZIP dari GitHub sesuai arahan Dicoding.
