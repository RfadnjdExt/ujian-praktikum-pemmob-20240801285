# Ujian Praktikum Pemrograman Mobile - Katalog Buku

| | |
|---|---|
| Nama Lengkap | Rafi Ahmadinejad Al Farisi |
| NIM | 20240801285 |
| Kategori NIM | Ganjil |
| Kelas | KH001 |
| Paket Soal | Paket 1 - Katalog Buku (Book Catalog) |

## Ketentuan NIM Ganjil yang Diterapkan

- AppBar: `[NIM] - [Judul]` (`20240801285 - Book Catalog`)
- Layout daftar: ListView
- Tema utama: Hijau / Teal
- Bahasa default: Inggris (en)
- NIM dicantumkan pada deskripsi/catatan (`body`) data POST

## Fitur

- Katalog buku dengan hapus (HTTP DELETE), tambah buku (HTTP POST), dan ubah status baca
- Data awal 5 buku dari REST API (`jsonplaceholder.typicode.com/posts?_limit=5`)
- Penyimpanan persisten ke `books.json` (path_provider): data tersimpan dimuat dulu, jika kosong ambil dari API
- Lokasi (geolocator) dengan koordinat fallback kampus jika izin ditolak
- Tema Light/Dark lewat tombol di AppBar
- Bahasa Indonesia/Inggris (`app_id.arb` dan `app_en.arb`) lewat drawer
- Validasi input, indikator loading, dan SnackBar

## Screenshot

### Katalog

| Light - EN | Dark - EN | Light - ID | Dark - ID |
|---|---|---|---|
| ![](screenshots/katalog_light_en.png) | ![](screenshots/katalog_dark_en.png) | ![](screenshots/katalog_light_id.png) | ![](screenshots/katalog_dark_id.png) |

### Drawer (profil dan pilihan bahasa)

| Light - EN | Dark - EN | Light - ID | Dark - ID |
|---|---|---|---|
| ![](screenshots/drawer_light_en.png) | ![](screenshots/drawer_dark_en.png) | ![](screenshots/drawer_light_id.png) | ![](screenshots/drawer_dark_id.png) |

### Tambah Buku

| Light - EN | Dark - EN | Light - ID | Dark - ID |
|---|---|---|---|
| ![](screenshots/tambah_light_en.png) | ![](screenshots/tambah_dark_en.png) | ![](screenshots/tambah_light_id.png) | ![](screenshots/tambah_dark_id.png) |

### Detail Buku

| Light - EN | Dark - EN | Light - ID | Dark - ID |
|---|---|---|---|
| ![](screenshots/detail_light_en.png) | ![](screenshots/detail_dark_en.png) | ![](screenshots/detail_light_id.png) | ![](screenshots/detail_dark_id.png) |

## Output `flutter test`

![flutter test](screenshots/flutter_test.png)

## Build dan Rilis APK

```bash
flutter build apk --release
```

File `app-release.apk` tersedia di menu GitHub Releases pada repositori ini.

## Cara Menjalankan

```bash
flutter pub get
flutter run
flutter test
```

