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

  test(
    'getAllMataKuliah mengembalikan data lengkap dan hapus hanya ID target',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_mk_crud_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final appDb = AppDatabase.withPath(p.join(tempDir.path, 'mk_crud.db'));
      addTearDown(appDb.close);
      final mkRepo = MataKuliahRepository(appDatabase: appDb);

      final db = await appDb.database;
      await db.delete('tugas');
      await db.delete('mata_kuliah');

      final idBasisData = await mkRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
          sks: 3,
          semester: 'Ganjil 2026',
        ),
      );
      final idMobile = await mkRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF202',
          namaMataKuliah: 'Pemrograman Mobile',
          namaDosen: 'Bu Sari',
          sks: 2,
          semester: 'Genap 2026',
        ),
      );

      final semua = await mkRepo.getAllMataKuliah();
      expect(semua, hasLength(2));
      expect(semua.map((mataKuliah) => mataKuliah.kodeMataKuliah), [
        'IF101',
        'IF202',
      ]);

      final basisData = semua.first;
      expect(basisData.id, idBasisData);
      expect(basisData.namaMataKuliah, 'Basis Data');
      expect(basisData.namaDosen, 'Pak Andi');
      expect(basisData.sks, 3);
      expect(basisData.semester, 'Ganjil 2026');

      await mkRepo.ubahMataKuliah(
        basisData.copyWith(
          namaDosen: 'Pak Andi, M.Kom.',
          sks: 4,
          semester: 'Ganjil 2027',
        ),
      );

      final setelahUbah = await mkRepo.getMataKuliahById(idBasisData);
      expect(setelahUbah, isNotNull);
      expect(setelahUbah!.namaDosen, 'Pak Andi, M.Kom.');
      expect(setelahUbah.sks, 4);
      expect(setelahUbah.semester, 'Ganjil 2027');
      expect(await mkRepo.getAllMataKuliah(), hasLength(2));

      final mobile = await mkRepo.getMataKuliahById(idMobile);
      expect(mobile, isNotNull);
      expect(mobile!.namaMataKuliah, 'Pemrograman Mobile');
      expect(mobile.sks, 2);

      await mkRepo.hapusMataKuliah(idBasisData);
      expect(await mkRepo.getMataKuliahById(idBasisData), isNull);
      expect(await mkRepo.getMataKuliahById(idMobile), isNotNull);
      expect(await mkRepo.getAllMataKuliah(), hasLength(1));
    },
  );

  test('tambah dan ubah mata kuliah menolak data wajib kosong atau SKS tidak valid', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_mk_validasi_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'mk_validasi.db'));
    addTearDown(appDb.close);
    final mkRepo = MataKuliahRepository(appDatabase: appDb);

    final dataTidakValid = [
      const MataKuliah(
        kodeMataKuliah: '   ',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
      ),
      const MataKuliah(
        kodeMataKuliah: 'IF101',
        namaMataKuliah: '   ',
        namaDosen: 'Pak Andi',
      ),
      const MataKuliah(
        kodeMataKuliah: 'IF101',
        namaMataKuliah: 'Basis Data',
        namaDosen: '   ',
      ),
      const MataKuliah(
        kodeMataKuliah: 'IF101',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
        sks: 0,
      ),
      const MataKuliah(
        kodeMataKuliah: 'IF101',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
        sks: -1,
      ),
      const MataKuliah(
        kodeMataKuliah: 'IF101',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
        sks: 25,
      ),
    ];

    for (final mataKuliah in dataTidakValid) {
      await expectLater(
        () => mkRepo.tambahMataKuliah(mataKuliah),
        throwsA(isA<ArgumentError>()),
      );
    }

    expect(await mkRepo.getAllMataKuliah(), hasLength(4));

    final id = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'IF303',
        namaMataKuliah: 'Kecerdasan Buatan',
        namaDosen: 'Pak Andi',
        sks: 3,
      ),
    );
    final mataKuliah = await mkRepo.getMataKuliahById(id);
    expect(mataKuliah, isNotNull);

    await expectLater(
      () => mkRepo.ubahMataKuliah(mataKuliah!.copyWith(namaDosen: '   ')),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => mkRepo.ubahMataKuliah(mataKuliah!.copyWith(sks: 0)),
      throwsA(isA<ArgumentError>()),
    );

    final setelahUbah = await mkRepo.getMataKuliahById(id);
    expect(setelahUbah!.namaDosen, 'Pak Andi');
    expect(setelahUbah.sks, 3);
  });
}
