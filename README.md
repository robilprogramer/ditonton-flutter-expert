# Ditonton — Movie & TV Series

[![CI](https://github.com/robilprogramer/ditonton-flutter-expert/actions/workflows/ci.yml/badge.svg)](https://github.com/robilprogramer/ditonton-flutter-expert/actions/workflows/ci.yml)

Aplikasi katalog Movie & TV Series (data dari TMDB) untuk submission akhir kelas Dicoding **Menjadi Flutter Developer Expert**. Aplikasi ini disiapkan supaya siap rilis: modular, memakai BLoC, dilindungi SSL pinning, terhubung ke Firebase Analytics & Crashlytics, dan diuji otomatis lewat GitHub Actions.

## Fitur

- **Movie**: Now Playing, Popular, Top Rated, detail + rekomendasi, pencarian, watchlist lokal.
- **TV Series**: Airing Today, Popular, Top Rated (masing-masing punya halaman daftar), detail + rekomendasi, informasi **season & episode** (dimuat saat season dibuka), pencarian, watchlist lokal.
- Watchlist tersimpan di SQLite dan tetap ada setelah aplikasi ditutup.

## Kriteria Proyek Akhir

| Kriteria | Implementasi |
| --- | --- |
| Continuous Integration | [`.github/workflows/ci.yml`](.github/workflows/ci.yml): setiap push/PR menjalankan `dart format`, `flutter analyze`, seluruh tes semua modul + coverage, lalu build APK. Badge status ada di atas. |
| Migrasi ke BLoC | `provider` sudah dihapus. State management memakai `flutter_bloc` (sealed event/state + `bloc_test`). Pencarian memakai debounce `rxdart` (`debounceTime` + `switchMap`). |
| SSL Pinning | [`packages/core/lib/src/network/ssl_pinning.dart`](packages/core/lib/src/network/ssl_pinning.dart): `SecurityContext(withTrustedRoots: false)` hanya mempercayai sertifikat `*.themoviedb.org` di `packages/core/assets/certificates/themoviedb.pem`. Handshake yang gagal dipetakan ke `SSLFailure`. |
| Firebase Analytics & Crashlytics | [`lib/firebase_setup.dart`](lib/firebase_setup.dart) + `AnalyticsService` di `core`: `screen_view` lewat `FirebaseAnalyticsObserver`, event `add_to_watchlist`/`remove_from_watchlist`, serta error Flutter/platform dikirim ke Crashlytics. |
| Modularisasi (opsional) | Pub workspace dengan modul `core`, `movie`, dan `tv_series`. |

## Arsitektur

```text
.
├── lib/                      # app shell: main, DI (get_it), routing, Firebase
├── packages/
│   ├── core/                 # tema, Failure, DatabaseHelper, SSL pinning, analytics, route names
│   ├── movie/                # data / domain / presentation (BLoC) fitur Movie
│   └── tv_series/            # data / domain / presentation (BLoC) fitur TV Series
├── test/                     # tes app shell (DI, routing, bootstrap)
├── integration_test/         # alur navigasi + verifikasi SSL pinning di perangkat
└── .github/workflows/ci.yml  # GitHub Actions
```

Setiap modul fitur menerapkan Clean Architecture (Data → Domain → Presentation). Modul fitur tidak saling import: navigasi lintas modul memakai nama route di `core` (`AppRoutes`).

## Persyaratan

- Flutter stable **3.50.1** (Dart 3.14.0). Cek dengan `flutter --version`.
- Android SDK 36, JDK 17+.

## Menjalankan aplikasi

```bash
flutter pub get
flutter run --dart-define-from-file=tmdb.local.json
```

Buat `tmdb.local.json` di root proyek dengan [API Key (v3) TMDB](https://www.themoviedb.org/settings/api) milik Anda. Git mengabaikan file ini.

```json
{"TMDB_API_KEY": "ISI_API_KEY_TMDB_ANDA"}
```

Jalankan pengujian SSL pinning ke TMDB dengan `flutter test integration_test/ssl_pinning_test.dart --dart-define-from-file=tmdb.local.json`. Pengujian unit, widget, dan navigasi memakai respons API tiruan.

### Mengaktifkan Firebase

1. Buat project di [Firebase Console](https://console.firebase.google.com/) dan tambahkan aplikasi Android dengan package name `com.dicoding.ditonton`.
2. Unduh `google-services.json` lalu simpan di `android/app/google-services.json`.
3. Aktifkan **Analytics** dan **Crashlytics** di console, lalu jalankan aplikasi.
4. Untuk menguji Crashlytics, buka **About** (hanya build debug/profile) lalu tekan **Test Crashlytics**. Buka ulang aplikasi supaya laporan crash terkirim.

Tanpa `google-services.json`, plugin Gradle Firebase dilewati dan aplikasi tetap berjalan normal dengan analytics nonaktif (`NoopAnalyticsService`).

### SSL pinning

Sertifikat yang di-pin adalah sertifikat server `*.themoviedb.org` (berlaku hingga 4 Mei 2027). Setelah TMDB memperbarui sertifikatnya, ganti berkas `.pem`:

```bash
openssl s_client -connect api.themoviedb.org:443 -servername api.themoviedb.org </dev/null \
  | openssl x509 -outform PEM > packages/core/assets/certificates/themoviedb.pem
```

## Pengujian

```bash
./test.sh                               # tes semua modul + ringkasan coverage gabungan (minimal 95%)
flutter analyze
flutter test integration_test/app_navigation_test.dart  # di emulator/perangkat
```

Coverage per modul pada saat penulisan: core 100%, movie 99,9%, tv_series 99,5%, app 95,7%, **total 99,3%**.

## Berkas submission

Hapus folder `build/` (dan `coverage/`) di root maupun di tiap `packages/*` sebelum membuat ZIP.
