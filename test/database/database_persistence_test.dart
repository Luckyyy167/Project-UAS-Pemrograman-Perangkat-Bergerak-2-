import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'Data profil, mata kuliah, tugas, relasi, dan pembaruan tetap persisten setelah database ditutup dan dibuka kembali',
    () async {
      final tempDir =
          Directory.systemTemp.createTempSync('taskora_persistensi_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final dbPath = p.join(tempDir.path, 'persistensi.db');

      // Sesi 1: Simpan data awal lalu tutup koneksi database.
      final appDb1 = AppDatabase.withPath(dbPath);
      final db1 = await appDb1.database;
      await db1.delete('tugas');
      await db1.delete('mata_kuliah');
      await db1.delete('mahasiswa');

      final mhsRepo1 = MahasiswaRepository(appDatabase: appDb1);
      final mkRepo1 = MataKuliahRepository(appDatabase: appDb1);
      final tugasRepo1 = TugasRepository(appDatabase: appDb1);

      await mhsRepo1.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '230102001',
          namaKampus: 'Universitas Taskora',
        ),
      );
      final mkId = await mkRepo1.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'TIF301',
          namaMataKuliah: 'Pemrograman Mobile',
          namaDosen: 'Bu Sari',
          sks: 3,
          semester: 'Semester 5',
        ),
      );
      final tugasId = await tugasRepo1.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Implementasi SQLite',
          deskripsi: 'Uji persistensi offline',
          tenggat: DateTime(2026, 12, 20, 23, 59),
          selesai: false,
        ),
      );

      await appDb1.close();

      // Sesi 2: Buka ulang database yang sama, verifikasi data & relasi, lalu ubah data.
      final appDb2 = AppDatabase.withPath(dbPath);
      final mhsRepo2 = MahasiswaRepository(appDatabase: appDb2);
      final mkRepo2 = MataKuliahRepository(appDatabase: appDb2);
      final tugasRepo2 = TugasRepository(appDatabase: appDb2);

      final profil2 = await mhsRepo2.getProfilMahasiswa();
      expect(profil2, isNotNull);
      expect(profil2!.nama, 'Lucky Dwi Darmawan');
      expect(profil2.nim, '230102001');
      expect(profil2.namaKampus, 'Universitas Taskora');

      final mk2 = await mkRepo2.getMataKuliahById(mkId);
      expect(mk2, isNotNull);
      expect(mk2!.namaMataKuliah, 'Pemrograman Mobile');
      expect(mk2.sks, 3);

      final tugas2 = await tugasRepo2.getTugasById(tugasId);
      expect(tugas2, isNotNull);
      expect(tugas2!.judulTugas, 'Implementasi SQLite');
      expect(tugas2.mataKuliahId, mkId);
      expect(tugas2.namaMataKuliah, 'Pemrograman Mobile');
      expect(tugas2.selesai, isFalse);

      // Ubah data sebelum ditutup lagi.
      await mhsRepo2.ubahProfilMahasiswa(
        profil2.copyWith(namaKampus: 'Institut Teknologi Taskora'),
      );
      await mkRepo2.ubahMataKuliah(mk2.copyWith(sks: 4));
      await tugasRepo2.ubahStatusTugas(
        tugasId,
        true,
        waktuSelesai: DateTime(2026, 12, 18, 10, 0),
      );

      await appDb2.close();

      // Sesi 3: Buka ulang lagi untuk memastikan seluruh perubahan persisten.
      final appDb3 = AppDatabase.withPath(dbPath);
      addTearDown(appDb3.close);
      final mhsRepo3 = MahasiswaRepository(appDatabase: appDb3);
      final mkRepo3 = MataKuliahRepository(appDatabase: appDb3);
      final tugasRepo3 = TugasRepository(appDatabase: appDb3);

      final profil3 = await mhsRepo3.getProfilMahasiswa();
      expect(profil3!.namaKampus, 'Institut Teknologi Taskora');

      final mk3 = await mkRepo3.getMataKuliahById(mkId);
      expect(mk3!.sks, 4);

      final tugas3 = await tugasRepo3.getTugasById(tugasId);
      expect(tugas3!.selesai, isTrue);
      expect(tugas3.namaMataKuliah, 'Pemrograman Mobile');
    },
  );
}
