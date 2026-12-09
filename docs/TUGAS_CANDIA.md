# Catatan Kerja Candia (`feature/candia-tugas-logic`)

Dokumen ini buat pegangan **Candia Purwa** saat ngerjain branch `feature/candia-tugas-logic`.
Fokusnya di bagian data dan logika bisnis **Tugas**: query `JOIN`, filter dan pencarian, ringkasan progres, aturan _overdue_, plus state buat dipakai di UI nanti.

> Catatan singkat: pakai package yang sudah ada di `pubspec.yaml` (`sqflite`, `provider`, `intl`, dan `sqflite_common_ffi` buat test). Tidak perlu nambah dependency baru atau bikin abstraksi yang belum kepakai.

---

## 1. Posisi Kode Sekarang

Dari repo yang sudah ada saat ini:

- `lib/models/tugas.dart` sudah ada, isinya field dasar (`id`, `mataKuliahId`, `judulTugas`, `deskripsi`, `tenggat`, `selesai`) plus `toMap()` dan `fromMap()`.
- `lib/repositories/tugas_repository.dart` sudah ada CRUD dasarnya (`tambahTugas`, `getAllTugas`, `getTugasById`, `getTugasByMataKuliah`, `getTugasByStatus`, `ubahTugas`, `ubahStatusTugas`, `hapusTugas`).
- `lib/core/database/app_database.dart` sudah bikin tabel `tugas` dengan foreign key ke `mata_kuliah`.
- Yang belum ada dan jadi tugas utama kamu: `lib/core/utils/date_formatter.dart` dan `lib/viewmodels/tugas_viewmodel.dart`, serta melengkapi `tugas.dart` dan `tugas_repository.dart`.

---

## 2. Fitur yang Harus Ada (Wajib vs Umum)

Supaya jelas mana yang harus langsung jadi dan mana yang jadi pendukung, ini pembagiannya dari sudut pandang produk, UI/UX, dan teknis mobile:

### A. Fitur Wajib (Harus Masuk di Branch Ini)

1. **Daftar Tugas Sekaligus Nama Mata Kuliah (`JOIN`)**
   Di layar daftar tugas, mahasiswa butuh langsung lihat judul tugas dan mata kuliahnya (misalnya "Basis Data" atau kode matkulnya), bukan cuma angka `mata_kuliah_id`. Query di `TugasRepository` harus pakai `JOIN` ke tabel `mata_kuliah` supaya datanya keambil dalam satu kali query, bukan ambil tugas lalu query matkul satu-satu.

2. **Aturan Tugas Telat (_Overdue_)**
   Tugas dihitung telat kalau statusnya belum selesai (`!selesai`) dan waktu tenggatnya sudah lewat dari waktu sekarang (`DateTime.now()`). Kalau tugas sudah dicentang selesai, meskipun tenggatnya sudah lewat, statusnya tidak boleh lagi dianggap _overdue_.

3. **Pencarian dan Filter Tugas**
   Mahasiswa yang tugasnya menumpuk butuh cepat nyari tugas. Sediakan pencarian pakai kata kunci (cek ke `judul_tugas`, `deskripsi`, dan `nama_mata_kuliah`) serta filter berdasarkan `mata_kuliah_id`, status (semua, belum selesai, selesai), atau khusus yang _overdue_. Semua query wajib pakai parameter `where` + `whereArgs` di SQLite, jangan pernah tempel string input langsung ke query SQL.

4. **Ringkasan Progres Tugas**
   Untuk bagian header atau dashboard, siapkan data ringkasan yang jelas: total tugas, berapa yang sudah selesai, berapa yang belum selesai, dan berapa yang sedang _overdue_. Pastikan hitungannya berasal dari data nyata di database, bukan angka tebakan.

5. **Format Tanggal yang Enak Dibaca Manusia**
   Jangan biarkan UI menampilkan string mentah `2026-12-07T22:41:00`. Di `date_formatter.dart`, pakai package `intl` untuk format tanggal yang rapi (misalnya `07 Des 2026, 22:41`) dan label bantu yang mudah dipahami saat dilihat sekilas (misalnya penanda hari ini, besok, atau sudah lewat).

6. **State UI yang Lengkap di ViewModel (Loading, Kosong, Error)**
   Bagian UI tidak boleh cuma siap saat datanya ada. `TugasViewModel` (`ChangeNotifier`) harus menyediakan `isLoading` saat data sedang diambil, `errorMessage` kalau ada kegagalan baca/tulis database, serta daftar tugas yang bisa dicek kosong atau tidaknya oleh UI (misalnya saat belum ada tugas sama sekali atau hasil pencarian tidak ketemu).

7. **Validasi Dasar Sebelum Simpan**
   Sebelum data masuk ke repository, pastikan input krusial aman: judul tugas tidak kosong (setelah di-`trim()`), dan `mataKuliahId` valid. Jangan ubah signature method CRUD yang sudah ada di `TugasRepository` supaya kode anggota tim lain tetap jalan.

### B. Fitur Umum Tambahan (Secukupnya, Jangan Berlebihan)

Hal-hal ini umum dipakai di aplikasi pengelola tugas dan ringan dikerjakan di ViewModel/Model:

- **Urutan prioritas otomatis**: urutkan tugas yang belum selesai dan tenggatnya paling dekat di paling atas, sedangkan tugas yang sudah selesai taruh di bawah atau dipisah filternya.
- **Reset filter cepat**: satu method `resetFilter()` di ViewModel supaya saat pengguna mengetik pencarian lalu ingin balik ke daftar awal, UI tinggal panggil satu fungsi.
- **`copyWith` di model `Tugas`**: memudahkan saat mau mengubah status selesai atau mengedit sebagian data tanpa bikin objek dari nol.

### C. Yang Sengaja Tidak Perlu Dibuat Dulu

Biar branch cepat beres dan tidak melebar ke luar fokus UAS:

- Tidak perlu bikin sistem notifikasi/alarm background dulu (itu urusan modul terpisah kalau memang diminta).
- Tidak perlu sinkronisasi cloud atau akun online, karena penyimpanan kita full lokal SQLite.
- Tidak perlu bikin kelas abstraksi berlapis-lapis untuk sesuatu yang cuma dipakai di satu tempat.

---

## 3. Rincian Tugas per File

1. **`lib/core/utils/date_formatter.dart`**
   - Buat helper format tanggal dan jam memakai `intl`.
   - Tambahkan fungsi label ringkas untuk tenggat (misalnya membedakan hari ini, besok, atau lewat tenggat).

2. **`lib/models/tugas.dart`**
   - Tambahkan field opsional hasil `JOIN` (`namaMataKuliah`, `kodeMataKuliah`).
   - Pastikan `toMap()` tidak ikut memasukkan field hasil `JOIN` karena kolomnya tidak ada di tabel `tugas`.
   - Tambahkan `copyWith(...)` dan getter `isOverdue`.

3. **`lib/repositories/tugas_repository.dart`**
   - Pertahankan seluruh method CRUD yang sudah ada.
   - Tambah query `JOIN` ke `mata_kuliah`.
   - Tambah method pencarian & filter kombinasi (keyword, mata kuliah, status, overdue).
   - Tambah method ringkasan (total, selesai, belum selesai, overdue).

4. **`lib/viewmodels/tugas_viewmodel.dart`**
   - Buat `TugasViewModel extends ChangeNotifier` dengan injeksi `TugasRepository` lewat constructor (nilai default `TugasRepository()`).
   - Kelola state: daftar tugas, ringkasan, `isLoading`, `errorMessage`, serta filter/keyword yang sedang aktif.
   - Sediakan aksi `loadTugas`, `setSearchKeyword`, `setFilter`, `resetFilter`, `tambahTugas`, `ubahTugas`, `toggleStatusTugas`, dan `hapusTugas`. Setiap aksi ubah data harus langsung memperbarui daftar tugas dan ringkasan, lalu panggil `notifyListeners()`.

5. **Unit Test di `test/`**
   - Manfaatkan `sqflite_common_ffi` yang sudah ada di `pubspec.yaml` untuk menguji query SQLite secara in-memory tanpa perlu emulator.
   - Pastikan test mencakup: format tanggal, semua kondisi `isOverdue`, query `JOIN`, filter/pencarian, ringkasan, serta perubahan state di `TugasViewModel` termasuk kondisi error.

---

## 4. Urutan Pengerjaan (Planning)

1. **Siapkan branch**
   Checkout dari `main` terbaru, lalu buat branch `feature/candia-tugas-logic`.
   _Cek selesai:_ `flutter pub get` dan `flutter analyze` jalan tanpa error.

2. **Buat `date_formatter.dart`**
   Tulis formatter tanggal dan label tenggat.
   _Cek selesai:_ unit test format tanggal lulus.

3. **Lengkapi `tugas.dart`**o
   Tambah field opsional `JOIN`, `copyWith`, dan getter `isOverdue`.
   _Cek selesai:_ unit test `fromMap`, `toMap`, dan skenario `isOverdue` (telat belum selesai, telat sudah selesai, belum telat) semuanya lulus.

4. **Tambah query `JOIN`, filter, search, dan ringkasan di `tugas_repository.dart`**
   Tulis query SQL terparameterisasi dan pastikan data `mata_kuliah` ikut terbawa.
   _Cek selesai:_ unit test repository dengan database in-memory (`sqflite_common_ffi`) lulus.

5. **Buat `tugas_viewmodel.dart`**
   Hubungkan repository ke `ChangeNotifier`, lengkapi state loading/kosong/error dan ringkasan.
   _Cek selesai:_ unit test ViewModel untuk load data, filter, mutasi CRUD, dan simulasi error lulus.

6. **Cek akhir sebelum push**
   Jalankan `flutter analyze` dan `flutter test` secara penuh. Pastikan tidak ada file di luar jatah branch yang ikut berubah tanpa alasan, lalu commit dan push ke `feature/candia-tugas-logic`.
