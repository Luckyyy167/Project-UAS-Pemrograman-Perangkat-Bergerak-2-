import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final path = await databaseFactory.getDatabasesPath();
    await databaseFactory.deleteDatabase('$path/pengelola_tugas.db');
  });

  test(
    'Database dapat menyimpan, membaca, mengubah, dan menghapus data',
    () async {
      final mataKuliahRepo = MataKuliahRepository();
      final tugasRepo = TugasRepository();

      // Simpan jumlah mata kuliah default.
      final mataKuliahAwal = await mataKuliahRepo.getAllMataKuliah();

      // 1. Tambah mata kuliah.
      final mataKuliahId = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Bapak Andi',
        ),
      );

      expect(mataKuliahId, greaterThan(0));

      // 2. Tambah tugas.
      final tugasId = await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mataKuliahId,
          judulTugas: 'Tugas Praktikum SQLite',
          deskripsi: 'Menguji CRUD database',
          tenggat: DateTime(2026, 12, 20),
        ),
      );

      expect(tugasId, greaterThan(0));

      // 3. Baca data tugas.
      var daftarTugas = await tugasRepo.getAllTugas();

      expect(daftarTugas.length, 1);
      expect(daftarTugas.first.judulTugas, 'Tugas Praktikum SQLite');
      expect(daftarTugas.first.selesai, false);

      // 4. Ubah status tugas.
      await tugasRepo.ubahStatusTugas(tugasId, true);

      final tugasDiubah = await tugasRepo.getTugasById(tugasId);

      expect(tugasDiubah!.selesai, true);

      // 5. Hapus tugas.
      await tugasRepo.hapusTugas(tugasId);

      daftarTugas = await tugasRepo.getAllTugas();

      expect(daftarTugas, isEmpty);

      // 6. Hapus mata kuliah.
      await mataKuliahRepo.hapusMataKuliah(mataKuliahId);

      final daftarMataKuliah = await mataKuliahRepo.getAllMataKuliah();

      expect(daftarMataKuliah.length, mataKuliahAwal.length);
      expect(daftarMataKuliah.any((mk) => mk.id == mataKuliahId), false);

      // Tutup database.
      await (await AppDatabase.instance.database).close();
    },
  );
}
