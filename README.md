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
- Koordinator Kelompok & manajemen integrasi branch (`main`, `feature/database`, `feature/ui`)
- Merancang skema database SQLite (`AppDatabase` v2), migrasi skema v1 ke v2, primary key, foreign key (`RESTRICT`), dan menjaga integritas relasi antar tabel
- Mengimplementasikan model, repository CRUD (`MahasiswaRepository`, `MataKuliahRepository`, `TugasRepository`, `PengaturanPengingatRepository`), query filter/pencarian/pengurutan/statistik, serta ViewModel (`MahasiswaViewModel`, `MataKuliahViewModel`, `PengingatViewModel`, dan detail tugas pada `TugasViewModel`)
- Membangun Design System Taskora (`AppColors`, `AppTextStyles`, `AppTheme`) dan komponen UI reusable (`AppCard`, `AppButton`, `StatusBadge`, `OfflineBanner`, `TaskoraHeader`, `TaskoraLogo`, `TaskoraBottomNavigation`)
- Mengimplementasikan seluruh 10 halaman UI Taskora (Login, Beranda, Daftar Tugas & Filter, Tambah/Edit Tugas, Detail Tugas, Daftar Mata Kuliah, Tambah Mata Kuliah, Ringkasan & Statistik beserta grafik bulanan, Notifikasi Pengingat, dan Pengaturan Profil) serta integrasi navigasi (`TaskoraApp`, `TaskoraShell`) dan responsivitas mobile
- Menulis pengujian pembuatan & migrasi database, relasi foreign key, persistensi SQLite, CRUD & statistik repository, widget test UI, serta pengujian integrasi aplikasi

- [ Candia Purwa | 362558302001 ]
  Jobdesk:
- Mengembangkan model, repository (`JOIN`, filter, pencarian, ringkasan), dan `TugasViewModel` (`refreshSilently`)
- Mengimplementasikan aturan tugas terlambat (_overdue_) dan `DateFormatter`
- Membangun tampilan _Apple Liquid Glass UI_ (`LiquidGlassContainer`, `AmbientGlassBackground`, komponen bersama, dan *floating pill* navigasi bawah pada halaman onboarding, 5 tab utama, serta Kalender Tenggat)
- Menambahkan animasi interaktif & *micro-interactions* (pergerakan *ambient orbs*, *shimmer* kartu hero, *spring press* `AppCard`, *sliding pill* navigasi bawah, animasi counter & progres lingkaran, serta transisi halus antar tab dan halaman modal)
- Membangun fitur **Kalender Tenggat** (`KalenderTenggatScreen`) yang terintegrasi dari header Daftar Tugas
- Mengaktifkan dukungan SQLite untuk browser Web (`sqflite_common_ffi_web`)
- Menulis unit test logika, repository (`sqflite_common_ffi`), dan ViewModel

- [ Freza M Akbar Azizi | 362558302076 ]
  Jobdesk
- Membuat `PreferencesService` untuk penyimpanan lokal preferensi tema menggunakan SharedPreferences
- Membuat `ThemeViewModel` (ChangeNotifier) untuk mengelola state tema aplikasi (Light, Dark, System)
- Menulis unit test pengujian aturan bisnis overdue (`test/business_rule_overdue_test.dart`) serta pengujian state & persistensi ThemeViewModel (`test/tugas_viewmodel_state_test.dart`)
- menambahkan animation sistem


- [ Stephanus Kurnia Lesmana | 362558302075 ]
Bertanggung jawab dalam pengembangan fitur pengingat tugas pada aplikasi Taskora, meliputi:
1. Mengembangkan sistem notifikasi lokal menggunakan Flutter Local Notifications.
2. Mengimplementasikan pengingat tugas 1 hari sebelum tenggat (H-1).
3. Mengimplementasikan notifikasi ketika tenggat tugas tiba.
4. Mengimplementasikan notifikasi untuk tugas yang terlambat dan belum diselesaikan.
5. Mengelola pengaturan pengingat global dan pengingat untuk setiap tugas.
6. Mengintegrasikan penjadwalan, pembatalan, dan penyesuaian notifikasi dengan operasi tambah, ubah, hapus, serta perubahan status tugas.
7. Menguji fungsionalitas notifikasi pada perangkat Android.