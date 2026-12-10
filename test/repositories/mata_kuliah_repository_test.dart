import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('CRUD mata kuliah mendukung sks, semester, pencarian, dan penjagaan relasi tugas', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_mk_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'mk.db'));
    final mkRepo = MataKuliahRepository(appDatabase: appDb);
    final tugasRepo = TugasRepository(appDatabase: appDb);

    final mkId = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF312',
        namaMataKuliah: 'Pemrograman Web Lanjut',
        namaDosen: 'Budi Santoso, S.Kom., M.T.',
        sks: 3,
        semester: 'Semester 5 — Ganjil 2026',
      ),
    );

    final mk = await mkRepo.getMataKuliahById(mkId);
    expect(mk, isNotNull);
    expect(mk!.sks, 3);
    expect(mk.semester, 'Semester 5 — Ganjil 2026');

    await mkRepo.ubahMataKuliah(mk.copyWith(sks: 4));
    expect((await mkRepo.getMataKuliahById(mkId))!.sks, 4);

    final cari = await mkRepo.cariMataKuliah('TIF312');
    expect(cari.length, 1);
    expect(cari.first.id, mkId);

    // Tambah tugas terkait untuk menguji proteksi relasi saat hapus.
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'REST API',
        deskripsi: 'Buat endpoint CRUD',
        tenggat: DateTime(2026, 12, 18, 23, 59),
      ),
    );

    expect(await mkRepo.countTugasByMataKuliah(mkId), 1);

    await expectLater(
      () => mkRepo.hapusMataKuliah(mkId),
      throwsA(isA<StateError>()),
    );

    // Hapus dengan opsi hapusTugasTerkait = true membersihkan tugas terkait dalam transaksi.
    await mkRepo.hapusMataKuliah(mkId, hapusTugasTerkait: true);
    expect(await mkRepo.getMataKuliahById(mkId), isNull);
    expect(await tugasRepo.getTugasByMataKuliah(mkId), isEmpty);

    await appDb.close();
  });
}
