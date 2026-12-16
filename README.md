# Taskora – Aplikasi Pengelola Tugas Kuliah

Taskora adalah aplikasi pengelola tugas kuliah berbasis Flutter yang membantu mahasiswa mencatat, mengatur, dan memantau tugas perkuliahan. Aplikasi ini menggunakan database lokal SQLite sehingga dapat dijalankan secara offline.

## 1. Teknologi yang Digunakan

- **Flutter** – Framework pengembangan aplikasi.
- **Dart** – Bahasa pemrograman.
- **SQLite (sqflite)** – Database lokal untuk menyimpan data.
- **Provider** – State management.
- **Shared Preferences** – Penyimpanan preferensi sederhana.
- **Intl** – Pengaturan format tanggal dan waktu.
- **Path** – Pengelolaan lokasi database.

## 2. Persyaratan Sistem

Pastikan perangkat sudah memiliki:

- Flutter SDK.
- Dart SDK (sudah termasuk dalam Flutter SDK).
- Android Studio atau Visual Studio Code.
- Android Emulator atau perangkat Android.
- Git.
- Koneksi internet saat pertama kali mengunduh dependency.

Periksa instalasi Flutter dengan perintah:

```bash
flutter doctor
```

Pastikan tidak ada konfigurasi penting yang bermasalah.

## 3. Clone Repository

Buka terminal, kemudian jalankan:

```bash
git clone https://github.com/Luckyyy167/Project-UAS-Pemrograman-Perangkat-Bergerak-2-.git
```

Masuk ke folder project:

```bash
cd project_uas_kelompok_2
```

Ganti `<URL_REPOSITORY>` dengan URL repository GitHub project.

## 4. Mengambil Dependency

Jalankan perintah berikut untuk mengunduh seluruh package yang dibutuhkan:

```bash
flutter pub get
```

Perintah ini membaca konfigurasi dependency dari `pubspec.yaml` dan mengunduh package yang diperlukan.

## 5. Memeriksa Perangkat

Untuk melihat perangkat atau emulator yang tersedia:

```bash
flutter devices
```

Pastikan emulator sudah berjalan atau perangkat Android sudah terhubung.

## 6. Menjalankan Aplikasi

Jalankan aplikasi dengan perintah:

```bash
flutter run
```

Jika terdapat beberapa perangkat, tentukan perangkat tujuan:

```bash
flutter run -d <DEVICE_ID>
```

Ganti `<DEVICE_ID>` dengan ID perangkat yang muncul dari perintah `flutter devices`.

## 7. Menjalankan di Emulator Android

1. Buka Android Studio.
2. Masuk ke Device Manager.
3. Jalankan Android Emulator.
4. Buka terminal pada folder project.
5. Jalankan:

```bash
flutter run
```

## 8. Menjalankan di iOS Simulator (macOS)

Jika menggunakan MacBook:

1. Pastikan Xcode sudah terinstal.
2. Buka iOS Simulator.
3. Periksa perangkat:

```bash
flutter devices
```

4. Jalankan aplikasi:

```bash
flutter run
```

## 9. Menjalankan Pengujian

Untuk menjalankan seluruh unit test:

```bash
flutter test
```

Untuk menjalankan pengujian database tertentu:

```bash
flutter test test/database/database_test.dart
```

Untuk memeriksa kualitas kode:

```bash
flutter analyze
```

## 10. Struktur Folder Project

```text
project_uas_kelompok_2/
├── android/
├── ios/
├── lib/
│   ├── core/
│   │   └── database/
│   ├── models/
│   ├── repositories/
│   ├── viewmodels/
│   ├── screens/
│   ├── widgets/
│   └── main.dart
├── test/
│   ├── database/
│   ├── repositories/
│   └── viewmodels/
├── assets/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

**Catatan:** Struktur folder di atas merupakan gambaran umum. Sesuaikan dengan struktur aktual repository.

## 11. Perintah Flutter yang Sering Digunakan

| Perintah | Fungsi |
|---|---|
| `flutter doctor` | Memeriksa konfigurasi Flutter |
| `flutter pub get` | Mengunduh dependency |
| `flutter devices` | Melihat perangkat yang tersedia |
| `flutter run` | Menjalankan aplikasi |
| `flutter analyze` | Memeriksa kesalahan kode |
| `flutter test` | Menjalankan seluruh pengujian |
| `flutter clean` | Membersihkan hasil build |
| `flutter pub upgrade` | Memperbarui dependency sesuai batas versi |

## 12. Catatan Database

Taskora menggunakan SQLite sebagai database lokal.

- Database disimpan pada perangkat.
- Aplikasi dapat digunakan tanpa koneksi internet setelah dependency dan aplikasi tersedia.
- Data tugas dan mata kuliah disimpan secara lokal.
- Pengelolaan database dilakukan melalui fitur `sqflite`.

## 13. Troubleshooting

**Jika dependency gagal diunduh:**

```bash
flutter pub get
```

**Jika aplikasi mengalami masalah build:**

```bash
flutter clean
flutter pub get
flutter run
```

**Jika perangkat tidak terdeteksi:**

```bash
flutter doctor
flutter devices
```

Pastikan emulator berjalan atau perangkat sudah terhubung dengan benar.

---

## 14. Tim Pengembang

Project ini dibuat sebagai tugas Ujian Akhir Semester (UAS) mata kuliah Pemrograman Perangkat Bergerak.

**Nama Aplikasi:** Taskora  
**Kategori:** Pengelola Tugas Kuliah  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Database:** SQLite  
**Mode:** Offline

