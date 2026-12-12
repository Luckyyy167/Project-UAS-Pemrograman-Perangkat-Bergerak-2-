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

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'Database dapat menyimpan, membaca, mengubah, dan menghapus data',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_crud_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final appDb = AppDatabase.withPath(
        p.join(tempDir.path, 'pengelola_tugas.db'),
      );
      final mataKuliahRepo = MataKuliahRepository(appDatabase: appDb);
      final tugasRepo = TugasRepository(appDatabase: appDb);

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
      await appDb.close();
    },
  );

  test(
    'Pembuatan database v2 membuat seluruh tabel, kolom, index, dan seed awal',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_v2_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final dbPath = p.join(tempDir.path, 'taskora_v2.db');
      final appDb = AppDatabase.withPath(dbPath);
      final db = await appDb.database;

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tableNames = tables.map((e) => e['name'] as String).toSet();

      expect(
        tableNames.containsAll([
          'mahasiswa',
          'mata_kuliah',
          'tugas',
          'pengaturan_pengingat',
        ]),
        isTrue,
      );

      final mkCols = (await db.rawQuery('PRAGMA table_info(mata_kuliah)'))
          .map((e) => e['name'] as String)
          .toSet();
      expect(
        mkCols,
        containsAll([
          'id',
          'kode_mata_kuliah',
          'nama_mata_kuliah',
          'nama_dosen',
          'sks',
          'semester',
        ]),
      );

      final tugasCols = (await db.rawQuery('PRAGMA table_info(tugas)'))
          .map((e) => e['name'] as String)
          .toSet();
      expect(
        tugasCols,
        containsAll([
          'id',
          'mata_kuliah_id',
          'judul_tugas',
          'deskripsi',
          'tenggat',
          'status',
          'selesai_pada',
          'pengingat_aktif',
          'notifikasi_dibaca',
        ]),
      );

      final mahasiswaCols = (await db.rawQuery('PRAGMA table_info(mahasiswa)'))
          .map((e) => e['name'] as String)
          .toSet();
      expect(
        mahasiswaCols,
        containsAll([
          'id',
          'nama',
          'nim',
          'nama_kampus',
          'dibuat_pada',
          'diperbarui_pada',
        ]),
      );

      final pengingatRows = await db.query('pengaturan_pengingat');
      expect(pengingatRows.length, 1);
      expect(pengingatRows.first['id'], 1);
      expect(pengingatRows.first['pengingat_aktif'], 1);
      expect(pengingatRows.first['jam_sebelum'], 24);

      final mkRows = await db.query('mata_kuliah');
      expect(mkRows, isEmpty);

      // Verifikasi nilai default sks = 3 dan foreign key aktif (ON DELETE RESTRICT).
      final mkId = await db.insert('mata_kuliah', {
        'kode_mata_kuliah': 'IF101',
        'nama_mata_kuliah': 'Basis Data',
        'nama_dosen': 'Pak Andi',
      });
      final mkInserted = await db.query(
        'mata_kuliah',
        where: 'id = ?',
        whereArgs: [mkId],
      );
      expect(mkInserted.single['sks'], 3);

      await db.insert('tugas', {
        'mata_kuliah_id': mkId,
        'judul_tugas': 'Uji FK',
        'deskripsi': 'Cek relasi',
        'tenggat': '2026-12-20T23:59:00.000',
        'status': 0,
      });

      await expectLater(
        () => db.delete('mata_kuliah', where: 'id = ?', whereArgs: [mkId]),
        throwsA(isA<DatabaseException>()),
      );

      await appDb.close();
    },
  );

  test(
    'Migration v1 ke v2 mempertahankan data lama dan menambahkan skema baru',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_mig_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final dbPath = p.join(tempDir.path, 'taskora_mig.db');

      // Buat database versi 1 dengan data lama.
      final v1Db = await openDatabase(
        dbPath,
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE mata_kuliah (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              kode_mata_kuliah TEXT NOT NULL,
              nama_mata_kuliah TEXT NOT NULL,
              nama_dosen TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE tugas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              mata_kuliah_id INTEGER NOT NULL,
              judul_tugas TEXT NOT NULL,
              deskripsi TEXT NOT NULL,
              tenggat TEXT NOT NULL,
              status INTEGER NOT NULL DEFAULT 0 CHECK (status IN (0, 1)),
              FOREIGN KEY (mata_kuliah_id)
                REFERENCES mata_kuliah (id)
                ON UPDATE CASCADE
                ON DELETE RESTRICT
            )
          ''');

          final mkId = await db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'TIF304',
            'nama_mata_kuliah': 'Pemrograman Perangkat Bergerak',
            'nama_dosen': 'Bu Sari',
          });

          await db.insert('tugas', {
            'mata_kuliah_id': mkId,
            'judul_tugas': 'Proyek UAS Flutter',
            'deskripsi': 'CRUD SQLite',
            'tenggat': '2026-12-08T23:59:00.000',
            'status': 0,
          });
          await db.insert('tugas', {
            'mata_kuliah_id': mkId,
            'judul_tugas': 'Setup Proyek',
            'deskripsi': 'Inisialisasi repo',
            'tenggat': '2026-12-01T23:59:00.000',
            'status': 1,
          });
        },
      );
      await v1Db.close();

      // Buka ulang menggunakan AppDatabase v2 untuk memicu onUpgrade.
      final appDb = AppDatabase.withPath(dbPath);
      final v2Db = await appDb.database;

      final mkRows = await v2Db.query('mata_kuliah');
      expect(mkRows.length, 1);
      expect(mkRows.first['kode_mata_kuliah'], 'TIF304');
      expect(mkRows.first['nama_mata_kuliah'], 'Pemrograman Perangkat Bergerak');
      expect(mkRows.first['nama_dosen'], 'Bu Sari');
      expect(mkRows.first['sks'], 3);
      expect(mkRows.first['semester'], '');

      final tugasRows = await v2Db.query('tugas', orderBy: 'id ASC');
      expect(tugasRows.length, 2);
      expect(tugasRows[0]['judul_tugas'], 'Proyek UAS Flutter');
      expect(tugasRows[0]['status'], 0);
      expect(tugasRows[0]['selesai_pada'], isNull);
      expect(tugasRows[0]['pengingat_aktif'], 1);
      expect(tugasRows[0]['notifikasi_dibaca'], 0);

      expect(tugasRows[1]['judul_tugas'], 'Setup Proyek');
      expect(tugasRows[1]['status'], 1);

      final pengingatRows = await v2Db.query('pengaturan_pengingat');
      expect(pengingatRows.length, 1);
      expect(pengingatRows.first['pengingat_aktif'], 1);
      expect(pengingatRows.first['jam_sebelum'], 24);

      final mahasiswaRows = await v2Db.query('mahasiswa');
      expect(mahasiswaRows, isEmpty);

      await appDb.close();
    },
  );
}
