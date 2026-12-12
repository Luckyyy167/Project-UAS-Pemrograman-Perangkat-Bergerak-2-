import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _tabelSkemaV2 = [
  'mahasiswa',
  'mata_kuliah',
  'pengaturan_pengingat',
  'tugas',
];

const _kolomSkemaV2 = <String, List<String>>{
  'mahasiswa': [
    'id',
    'nama',
    'nim',
    'nama_kampus',
    'dibuat_pada',
    'diperbarui_pada',
  ],
  'mata_kuliah': [
    'id',
    'kode_mata_kuliah',
    'nama_mata_kuliah',
    'nama_dosen',
    'sks',
    'semester',
  ],
  'pengaturan_pengingat': [
    'id',
    'pengingat_aktif',
    'jam_sebelum',
    'diperbarui_pada',
  ],
  'tugas': [
    'id',
    'mata_kuliah_id',
    'judul_tugas',
    'deskripsi',
    'tenggat',
    'status',
    'selesai_pada',
    'pengingat_aktif',
    'notifikasi_dibaca',
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late String dbPath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('taskora_migrasi_');
    dbPath = p.join(tempDir.path, AppDatabase.databaseName);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('migrasi database v1 ke v2', () {
    test('mempertahankan data v1 dan menerapkan default kolom baru', () async {
      await _buatDatabaseV1(dbPath);

      final appDb = AppDatabase.withPath(dbPath);
      addTearDown(appDb.close);
      final db = await appDb.database;

      expect(await _versiDatabase(db), AppDatabase.databaseVersion);

      final mataKuliah = await db.query('mata_kuliah', orderBy: 'id ASC');
      expect(mataKuliah, hasLength(2));
      expect(mataKuliah[0]['kode_mata_kuliah'], 'TIF304');
      expect(
        mataKuliah[0]['nama_mata_kuliah'],
        'Pemrograman Perangkat Bergerak',
      );
      expect(mataKuliah[0]['nama_dosen'], 'Bu Sari');
      expect(mataKuliah[0]['sks'], 3);
      expect(mataKuliah[0]['semester'], '');
      expect(mataKuliah[1]['kode_mata_kuliah'], 'TRPL201');
      expect(mataKuliah[1]['nama_mata_kuliah'], 'Pemrograman Mobile');
      expect(mataKuliah[1]['sks'], 3);
      expect(mataKuliah[1]['semester'], '');

      final tugas = await db.query('tugas', orderBy: 'id ASC');
      expect(tugas, hasLength(2));
      expect(tugas[0]['mata_kuliah_id'], mataKuliah[0]['id']);
      expect(tugas[0]['judul_tugas'], 'Proyek UAS Flutter');
      expect(tugas[0]['deskripsi'], 'CRUD SQLite');
      expect(tugas[0]['tenggat'], '2026-12-08T23:59:00.000');
      expect(tugas[0]['status'], 0);
      expect(tugas[0]['selesai_pada'], isNull);
      expect(tugas[0]['pengingat_aktif'], 1);
      expect(tugas[0]['notifikasi_dibaca'], 0);
      expect(tugas[1]['judul_tugas'], 'Setup Proyek');
      expect(tugas[1]['status'], 1);
      expect(tugas[1]['selesai_pada'], isNull);
      expect(tugas[1]['pengingat_aktif'], 1);
      expect(tugas[1]['notifikasi_dibaca'], 0);

      final pengaturan = await db.query('pengaturan_pengingat');
      expect(pengaturan, hasLength(1));
      expect(pengaturan.single['id'], 1);
      expect(pengaturan.single['pengingat_aktif'], 1);
      expect(pengaturan.single['jam_sebelum'], 24);
      expect(
        DateTime.tryParse(pengaturan.single['diperbarui_pada'] as String),
        isNotNull,
      );

      expect(await db.query('mahasiswa'), isEmpty);
    });

    test('menambahkan tabel dan kolom baru tanpa duplikasi', () async {
      await _buatDatabaseV1(dbPath);

      final appDb = AppDatabase.withPath(dbPath);
      addTearDown(appDb.close);
      final db = await appDb.database;

      final tabel = await _namaTabel(db);
      expect(tabel, _tabelSkemaV2);
      expect(tabel.toSet(), hasLength(tabel.length));

      final kolom = <String, List<String>>{
        for (final tabel in _tabelSkemaV2) tabel: await _namaKolom(db, tabel),
      };

      for (final entry in _kolomSkemaV2.entries) {
        expect(kolom[entry.key], entry.value);
        expect(
          entry.value.toSet(),
          hasLength(entry.value.length),
          reason: 'Kolom tabel ${entry.key} tidak boleh duplikat',
        );
      }

      final kolomMataKuliah = await _infoKolom(db, 'mata_kuliah');
      _expectKolom(
        kolomMataKuliah['sks'],
        type: 'INTEGER',
        notNull: 1,
        defaultValue: '3',
      );
      _expectKolom(
        kolomMataKuliah['semester'],
        type: 'TEXT',
        notNull: 1,
        defaultValue: "''",
      );

      final kolomTugas = await _infoKolom(db, 'tugas');
      _expectKolom(kolomTugas['selesai_pada'], type: 'TEXT', notNull: 0);
      _expectKolom(
        kolomTugas['pengingat_aktif'],
        type: 'INTEGER',
        notNull: 1,
        defaultValue: '1',
      );
      _expectKolom(
        kolomTugas['notifikasi_dibaca'],
        type: 'INTEGER',
        notNull: 1,
        defaultValue: '0',
      );

      final foreignKeys = await db.rawQuery('PRAGMA foreign_key_list(tugas)');
      expect(foreignKeys, hasLength(1));
      expect(foreignKeys.single['table'], 'mata_kuliah');
      expect(foreignKeys.single['from'], 'mata_kuliah_id');
      expect(foreignKeys.single['to'], 'id');
      expect(foreignKeys.single['on_update'], 'CASCADE');
      expect(foreignKeys.single['on_delete'], 'RESTRICT');

      expect(
        (await db.rawQuery('PRAGMA foreign_keys')).single['foreign_keys'],
        1,
      );
      expect(
        (await db.rawQuery('PRAGMA integrity_check')).single['integrity_check'],
        'ok',
      );
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    });

    test(
      'mempertahankan index v1 dan membuat index baru tanpa duplikasi',
      () async {
        await _buatDatabaseV1(dbPath);

        final appDb = AppDatabase.withPath(dbPath);
        addTearDown(appDb.close);
        final db = await appDb.database;

        final index = await _namaIndex(db, 'tugas');
        expect(index, [
          'idx_tugas_mata_kuliah',
          'idx_tugas_status_tenggat',
          'idx_tugas_tenggat',
        ]);
        expect(index.toSet(), hasLength(index.length));

        expect(await _kolomIndex(db, 'idx_tugas_mata_kuliah'), [
          'mata_kuliah_id',
        ]);
        expect(await _kolomIndex(db, 'idx_tugas_status_tenggat'), [
          'status',
          'tenggat',
        ]);
        expect(await _kolomIndex(db, 'idx_tugas_tenggat'), ['tenggat']);
      },
    );

    test(
      'database hasil migrasi dapat dipakai untuk CRUD dan relasi',
      () async {
        await _buatDatabaseV1(dbPath);

        final appDb = AppDatabase.withPath(dbPath);
        addTearDown(appDb.close);

        final mataKuliahRepo = MataKuliahRepository(appDatabase: appDb);
        final tugasRepo = TugasRepository(appDatabase: appDb);
        final mahasiswaRepo = MahasiswaRepository(appDatabase: appDb);
        final pengingatRepo = PengaturanPengingatRepository(appDatabase: appDb);

        final tugasAwal = await tugasRepo.getAllTugas();
        expect(tugasAwal, hasLength(2));
        expect(tugasAwal.first.judulTugas, 'Setup Proyek');
        expect(tugasAwal.first.selesai, isTrue);
        expect(tugasAwal.last.judulTugas, 'Proyek UAS Flutter');
        expect(tugasAwal.last.selesai, isFalse);
        expect(tugasAwal.last.namaMataKuliah, 'Pemrograman Perangkat Bergerak');

        final mataKuliahId = await mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF401',
            namaMataKuliah: 'Kecerdasan Buatan',
            namaDosen: 'Pak Andi',
            sks: 4,
            semester: 'Ganjil 2026',
          ),
        );
        expect(mataKuliahId, greaterThan(0));

        final tugasId = await tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mataKuliahId,
            judulTugas: 'Tugas Setelah Migrasi',
            deskripsi: 'CRUD pada database hasil upgrade',
            tenggat: DateTime(2026, 12, 31, 23, 59),
          ),
        );
        expect(tugasId, greaterThan(0));

        await tugasRepo.ubahStatusTugas(tugasId, true);
        final tugasBaru = await tugasRepo.getTugasById(tugasId);
        expect(tugasBaru, isNotNull);
        expect(tugasBaru!.selesai, isTrue);
        expect(tugasBaru.selesaiPada, isNotNull);
        expect(tugasBaru.notifikasiDibaca, isTrue);
        expect(await tugasRepo.getAllTugas(), hasLength(3));

        final profilId = await mahasiswaRepo.simpanProfilMahasiswa(
          const Mahasiswa(
            nama: 'Budi Santoso',
            nim: '213040001',
            namaKampus: 'Politeknik Negeri Bandung',
          ),
        );
        expect(profilId, greaterThan(0));
        expect(await mahasiswaRepo.sudahLogin(), isTrue);
        final profil = await mahasiswaRepo.getProfilMahasiswa();
        expect(profil, isNotNull);
        expect(profil!.nama, 'Budi Santoso');
        expect(profil.nim, '213040001');
        expect(profil.namaKampus, 'Politeknik Negeri Bandung');

        final pengaturan = await pengingatRepo.getPengaturan();
        expect(pengaturan.pengingatAktif, isTrue);
        expect(pengaturan.jamSebelum, 24);
        await pengingatRepo.setPengingatOtomatisAktif(false);
        expect((await pengingatRepo.getPengaturan()).pengingatAktif, isFalse);

        await expectLater(
          () => mataKuliahRepo.hapusMataKuliah(mataKuliahId),
          throwsA(isA<StateError>()),
        );

        await tugasRepo.hapusTugas(tugasId);
        await mataKuliahRepo.hapusMataKuliah(mataKuliahId);
        await mahasiswaRepo.hapusProfilMahasiswa(profilId);

        expect(await mahasiswaRepo.sudahLogin(), isFalse);
        expect(await tugasRepo.getAllTugas(), hasLength(2));
      },
    );

    test(
      'membuka ulang database hasil migrasi tidak menggandakan data atau skema',
      () async {
        await _buatDatabaseV1(dbPath);

        final appDbPertama = AppDatabase.withPath(dbPath);
        var db = await appDbPertama.database;
        final tabelAwal = await _namaTabel(db);
        final kolomAwal = <String, List<String>>{
          for (final tabel in tabelAwal) tabel: await _namaKolom(db, tabel),
        };
        final mataKuliahAwal = await db.query('mata_kuliah', orderBy: 'id ASC');
        final tugasAwal = await db.query('tugas', orderBy: 'id ASC');
        final pengaturanAwal = await db.query('pengaturan_pengingat');
        await appDbPertama.close();

        final appDbKedua = AppDatabase.withPath(dbPath);
        addTearDown(appDbKedua.close);
        db = await appDbKedua.database;

        expect(await _versiDatabase(db), AppDatabase.databaseVersion);
        expect(await _namaTabel(db), tabelAwal);
        for (final tabel in tabelAwal) {
          expect(await _namaKolom(db, tabel), kolomAwal[tabel]);
        }
        expect(
          await db.query('mata_kuliah', orderBy: 'id ASC'),
          mataKuliahAwal,
        );
        expect(await db.query('tugas', orderBy: 'id ASC'), tugasAwal);
        expect(await db.query('pengaturan_pengingat'), pengaturanAwal);
        expect(await db.query('pengaturan_pengingat'), hasLength(1));
      },
    );

    test(
      'migrasi ulang pada skema yang sudah lengkap tetap idempoten',
      () async {
        await _buatDatabaseV1(dbPath);

        final appDbPertama = AppDatabase.withPath(dbPath);
        var db = await appDbPertama.database;
        await db.update(
          'pengaturan_pengingat',
          {'pengingat_aktif': 0, 'jam_sebelum': 12},
          where: 'id = ?',
          whereArgs: [1],
        );
        await db.execute('PRAGMA user_version = 1');
        await appDbPertama.close();

        final appDbKedua = AppDatabase.withPath(dbPath);
        addTearDown(appDbKedua.close);
        db = await appDbKedua.database;

        expect(await _versiDatabase(db), AppDatabase.databaseVersion);

        final tabel = await _namaTabel(db);
        expect(tabel, _tabelSkemaV2);

        final kolom = <String, List<String>>{
          for (final tabel in _tabelSkemaV2) tabel: await _namaKolom(db, tabel),
        };

        for (final entry in _kolomSkemaV2.entries) {
          expect(kolom[entry.key], entry.value);
          expect(
            entry.value.toSet(),
            hasLength(entry.value.length),
            reason: 'Kolom tabel ${entry.key} tidak boleh duplikat',
          );
        }

        expect(await _namaIndex(db, 'tugas'), [
          'idx_tugas_mata_kuliah',
          'idx_tugas_status_tenggat',
          'idx_tugas_tenggat',
        ]);
        expect(await db.query('mata_kuliah'), hasLength(2));
        expect(await db.query('tugas'), hasLength(2));

        final pengaturan = await db.query('pengaturan_pengingat');
        expect(pengaturan, hasLength(1));
        expect(pengaturan.single['pengingat_aktif'], 0);
        expect(pengaturan.single['jam_sebelum'], 12);
      },
    );

    test(
      'migrasi v2 ke v3 membersihkan seed lama tanpa tugas sambil mempertahankan data pengguna dan relasi tugas',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('taskora_v2_v3_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final dbPath = p.join(tempDir.path, 'pengelola_tugas.db');

        // Buat database v2 berisi: 2 seed tanpa tugas, 1 seed yang sudah punya tugas, 1 matkul pengguna.
        final v2Db = await openDatabase(
          dbPath,
          version: 2,
          onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE mahasiswa (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nama TEXT NOT NULL,
                nim TEXT NOT NULL,
                nama_kampus TEXT NOT NULL,
                dibuat_pada TEXT NOT NULL,
                diperbarui_pada TEXT NOT NULL
              )
            ''');
            await db.execute('''
              CREATE TABLE mata_kuliah (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kode_mata_kuliah TEXT NOT NULL,
                nama_mata_kuliah TEXT NOT NULL,
                nama_dosen TEXT NOT NULL,
                sks INTEGER NOT NULL DEFAULT 3,
                semester TEXT NOT NULL DEFAULT ''
              )
            ''');
            await db.execute('''
              CREATE TABLE tugas (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                mata_kuliah_id INTEGER NOT NULL,
                judul_tugas TEXT NOT NULL,
                deskripsi TEXT NOT NULL,
                tenggat TEXT NOT NULL,
                status INTEGER NOT NULL DEFAULT 0,
                selesai_pada TEXT,
                pengingat_aktif INTEGER NOT NULL DEFAULT 1,
                notifikasi_dibaca INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY (mata_kuliah_id) REFERENCES mata_kuliah (id)
                  ON UPDATE CASCADE ON DELETE RESTRICT
              )
            ''');
            await db.execute('''
              CREATE TABLE pengaturan_pengingat (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                pengingat_aktif INTEGER NOT NULL DEFAULT 1,
                jam_sebelum INTEGER NOT NULL DEFAULT 24,
                diperbarui_pada TEXT NOT NULL
              )
            ''');

            // Seed tanpa tugas (harus dibersihkan).
            await db.insert('mata_kuliah', {
              'kode_mata_kuliah': 'TRPL202',
              'nama_mata_kuliah': 'Basis Data',
              'nama_dosen': 'Dosen Basis Data',
              'sks': 3,
              'semester': 'Ganjil 2026',
            });
            await db.insert('mata_kuliah', {
              'kode_mata_kuliah': 'TRPL203',
              'nama_mata_kuliah': 'Metodologi Perangkat Lunak',
              'nama_dosen': 'Dosen Metodologi Perangkat Lunak',
              'sks': 3,
              'semester': 'Ganjil 2026',
            });

            // Seed yang sudah memiliki tugas (harus dipertahankan demi integritas FK).
            final seedDenganTugasId = await db.insert('mata_kuliah', {
              'kode_mata_kuliah': 'TRPL201',
              'nama_mata_kuliah': 'Pemrograman Mobile',
              'nama_dosen': 'Dosen Pemrograman Mobile',
              'sks': 3,
              'semester': 'Ganjil 2026',
            });
            await db.insert('tugas', {
              'mata_kuliah_id': seedDenganTugasId,
              'judul_tugas': 'Tugas User',
              'deskripsi': 'Tetap aman',
              'tenggat': '2026-12-20T23:59:00.000',
              'status': 0,
            });

            // Mata kuliah buatan pengguna meskipun namanya sama (harus dipertahankan).
            await db.insert('mata_kuliah', {
              'kode_mata_kuliah': 'IF999',
              'nama_mata_kuliah': 'Basis Data',
              'nama_dosen': 'Pak Budi',
              'sks': 4,
              'semester': 'Semester 5',
            });
          },
        );
        await v2Db.close();

        // Buka via AppDatabase (versi 3) untuk menjalankan migrasi v2 -> v3.
        final appDb = AppDatabase.withPath(dbPath);
        addTearDown(appDb.close);
        final db = await appDb.database;

        expect(await _versiDatabase(db), AppDatabase.databaseVersion);

        final sisaMatkul = await db.query('mata_kuliah', orderBy: 'id ASC');
        expect(sisaMatkul, hasLength(2));
        expect(sisaMatkul[0]['kode_mata_kuliah'], 'TRPL201');
        expect(sisaMatkul[1]['kode_mata_kuliah'], 'IF999');

        final tugas = await db.query('tugas');
        expect(tugas, hasLength(1));
        expect(tugas.single['judul_tugas'], 'Tugas User');
      },
    );

    test(
      'migrasi v3 ke v4 membersihkan seed lama dengan semester kosong tanpa menyentuh mahasiswa, tugas, atau matkul pengguna',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('taskora_v3_v4_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final dbPath = p.join(tempDir.path, 'pengelola_tugas.db');

        // Simulasikan kondisi aktual simulator: user_version = 3 dan 4 seed dengan semester ''.
        final v3Db = await openDatabase(
          dbPath,
          version: 3,
          onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE mahasiswa (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                nama TEXT NOT NULL,
                nim TEXT NOT NULL,
                nama_kampus TEXT NOT NULL,
                dibuat_pada TEXT NOT NULL,
                diperbarui_pada TEXT NOT NULL
              )
            ''');
            await db.execute('''
              CREATE TABLE mata_kuliah (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kode_mata_kuliah TEXT NOT NULL,
                nama_mata_kuliah TEXT NOT NULL,
                nama_dosen TEXT NOT NULL,
                sks INTEGER NOT NULL DEFAULT 3,
                semester TEXT NOT NULL DEFAULT ''
              )
            ''');
            await db.execute('''
              CREATE TABLE tugas (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                mata_kuliah_id INTEGER NOT NULL,
                judul_tugas TEXT NOT NULL,
                deskripsi TEXT NOT NULL,
                tenggat TEXT NOT NULL,
                status INTEGER NOT NULL DEFAULT 0,
                selesai_pada TEXT,
                pengingat_aktif INTEGER NOT NULL DEFAULT 1,
                notifikasi_dibaca INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY (mata_kuliah_id) REFERENCES mata_kuliah (id)
                  ON UPDATE CASCADE ON DELETE RESTRICT
              )
            ''');
            await db.execute('''
              CREATE TABLE pengaturan_pengingat (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                pengingat_aktif INTEGER NOT NULL DEFAULT 1,
                jam_sebelum INTEGER NOT NULL DEFAULT 24,
                diperbarui_pada TEXT NOT NULL
              )
            ''');

            await db.insert('mahasiswa', {
              'nama': 'Lucky Dwi Darmawan',
              'nim': '362558302010',
              'nama_kampus': 'Politeknik Negeri Banyuwangi',
              'dibuat_pada': '2026-12-13T00:00:00.000',
              'diperbarui_pada': '2026-12-13T00:00:00.000',
            });

            for (final seed in const [
              ('TRPL201', 'Pemrograman Mobile', 'Dosen Pemrograman Mobile'),
              ('TRPL202', 'Basis Data', 'Dosen Basis Data'),
              (
                'TRPL203',
                'Metodologi Perangkat Lunak',
                'Dosen Metodologi Perangkat Lunak',
              ),
              ('TRPL204', 'Interoperabilitas', 'Dosen Interoperabilitas'),
            ]) {
              await db.insert('mata_kuliah', {
                'kode_mata_kuliah': seed.$1,
                'nama_mata_kuliah': seed.$2,
                'nama_dosen': seed.$3,
                'sks': 3,
                'semester': '',
              });
            }
          },
        );
        await v3Db.close();

        final appDb = AppDatabase.withPath(dbPath);
        addTearDown(appDb.close);
        final db = await appDb.database;

        expect(await _versiDatabase(db), AppDatabase.databaseVersion);
        expect(await db.query('mata_kuliah'), isEmpty);

        final mahasiswa = await db.query('mahasiswa');
        expect(mahasiswa, hasLength(1));
        expect(mahasiswa.single['nama'], 'Lucky Dwi Darmawan');
      },
    );
  });
}

Future<void> _buatDatabaseV1(String path) async {
  final db = await openDatabase(
    path,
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
          status INTEGER NOT NULL DEFAULT 0
            CHECK (status IN (0, 1)),
          FOREIGN KEY (mata_kuliah_id)
            REFERENCES mata_kuliah (id)
            ON UPDATE CASCADE
            ON DELETE RESTRICT
        )
      ''');

      await db.execute('''
        CREATE INDEX idx_tugas_mata_kuliah
        ON tugas (mata_kuliah_id)
      ''');

      final mataKuliahId = await db.insert('mata_kuliah', {
        'kode_mata_kuliah': 'TIF304',
        'nama_mata_kuliah': 'Pemrograman Perangkat Bergerak',
        'nama_dosen': 'Bu Sari',
      });
      final mataKuliahKeduaId = await db.insert('mata_kuliah', {
        'kode_mata_kuliah': 'TRPL201',
        'nama_mata_kuliah': 'Pemrograman Mobile',
        'nama_dosen': 'Dosen Pemrograman Mobile',
      });

      await db.insert('tugas', {
        'mata_kuliah_id': mataKuliahId,
        'judul_tugas': 'Proyek UAS Flutter',
        'deskripsi': 'CRUD SQLite',
        'tenggat': '2026-12-08T23:59:00.000',
        'status': 0,
      });
      await db.insert('tugas', {
        'mata_kuliah_id': mataKuliahKeduaId,
        'judul_tugas': 'Setup Proyek',
        'deskripsi': 'Inisialisasi repo',
        'tenggat': '2026-12-01T23:59:00.000',
        'status': 1,
      });
    },
  );
  await db.close();
}

Future<int> _versiDatabase(Database db) async {
  final rows = await db.rawQuery('PRAGMA user_version');
  return (rows.single['user_version'] as num).toInt();
}

Future<List<String>> _namaTabel(Database db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master "
    "WHERE type = 'table' AND name NOT LIKE 'sqlite_%' "
    'ORDER BY name',
  );
  return rows.map((row) => row['name'] as String).toList();
}

Future<List<String>> _namaKolom(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA table_info($table)');
  return rows.map((row) => row['name'] as String).toList();
}

Future<Map<String, Map<String, Object?>>> _infoKolom(
  Database db,
  String table,
) async {
  final rows = await db.rawQuery('PRAGMA table_info($table)');
  return {
    for (final row in rows)
      row['name'] as String: Map<String, Object?>.from(row),
  };
}

Future<List<String>> _namaIndex(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA index_list($table)');
  final names = rows.map((row) => row['name'] as String).toList()..sort();
  return names;
}

Future<List<String>> _kolomIndex(Database db, String index) async {
  final rows = await db.rawQuery('PRAGMA index_info($index)');
  final sorted = [...rows]
    ..sort((a, b) => (a['seqno'] as int).compareTo(b['seqno'] as int));
  return sorted.map((row) => row['name'] as String).toList();
}

void _expectKolom(
  Map<String, Object?>? column, {
  required String type,
  required int notNull,
  String? defaultValue,
}) {
  expect(column, isNotNull);
  expect(column!['type'], type);
  expect(column['notnull'], notNull);
  if (defaultValue != null) {
    expect(column['dflt_value'], defaultValue);
  }
}
