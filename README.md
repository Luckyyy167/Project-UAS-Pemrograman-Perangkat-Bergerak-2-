Proyek Aplikasi Flutter Offline

1. Informasi Proyek

Nama Aplikasi: Pengelola Tugas Kuliah
Politeknik Negeri Banyuwangi
Kelas: TRPL 2E
Platform: Android/IOS
Penyimpanan: SQLite [sqflite / Drift]
State Management [Provider / Riverpod]

Deskripsi Singkat
Aplikasi ini ditujukan untuk mahasiswa yang ingin mengelola mata kuliah dan memantau tenggat tugas. Aplikasi membantu pengguna mencatat tugas,
menentukan tenggat dan status pengerjaan, serta melihat tugas berdasarkan mata kuliah atau status. Aplikasi juga menandai tugas yang telah melewati tenggat tetapi belum selesai.

2. Anggota Kelompok & Pembagian Jobdesk

- [ Lucky Dwi Darmawan | 362558302010 ]
  Jobdesk:
- Koordinator Kelompok
- Merancang Skema Database
- Menentukan Primary Repository, Foreign Key, Mengimplementasikan CRUD
- Menjaga Integritas Relasi

- [ Candia Purwa | 362558302001 ]
  Jobdesk:
- Mengembangkan model, repository (`JOIN`, filter, pencarian, ringkasan), dan `TugasViewModel`
- Mengimplementasikan aturan tugas terlambat (_overdue_) dan `DateFormatter`
- Membangun antarmuka dashboard Tugas (_Liquid Glass UI_)
- Menulis unit test logika, repository (`sqflite_common_ffi`), dan ViewModel

- [ Freza M Akbar Azizi | 362558302076 ]
  Jobdesk
- Membuat `PreferencesService` untuk penyimpanan lokal preferensi tema menggunakan SharedPreferences
- Membuat `ThemeViewModel` (ChangeNotifier) untuk mengelola state tema aplikasi (Light, Dark, System)
- Menulis unit test pengujian aturan bisnis overdue (`test/business_rule_overdue_test.dart`) serta pengujian state & persistensi ThemeViewModel (`test/tugas_viewmodel_state_test.dart`)

