import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late String dbPath;
  late AppDatabase appDb;
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('taskora_db_create_');
    dbPath = p.join(tempDir.path, 'pengelola_tugas.db');
    appDb = AppDatabase.withPath(dbPath);
    db = await appDb.database;
  });

  tearDown(() async {
    await appDb.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('pembuatan skema database v2', () {
    test('membuat file database v2 dan mengaktifkan foreign key', () async {
      expect(File(dbPath).existsSync(), isTrue);

      final versi = await db.rawQuery('PRAGMA user_version');
      expect(versi.single['user_version'], AppDatabase.databaseVersion);

      final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');
      expect(foreignKeys.single['foreign_keys'], 1);

      final tabel = await db.rawQuery(
        "SELECT name FROM sqlite_master "
        "WHERE type = 'table' AND name NOT LIKE 'sqlite_%' "
        "ORDER BY name",
      );
      expect(tabel.map((row) => row['name']).toList(), [
        'mahasiswa',
        'mata_kuliah',
        'pengaturan_pengingat',
        'tugas',
      ]);
    });

    test(
      'membuat kolom, tipe, primary key, dan NOT NULL sesuai skema',
      () async {
        final mahasiswa = await _tableInfo(db, 'mahasiswa');
        expect(mahasiswa.keys, [
          'id',
          'nama',
          'nim',
          'nama_kampus',
          'dibuat_pada',
          'diperbarui_pada',
        ]);
        _expectColumn(mahasiswa['id'], type: 'INTEGER', primaryKey: 1);
        for (final nama in [
          'nama',
          'nim',
          'nama_kampus',
          'dibuat_pada',
          'diperbarui_pada',
        ]) {
          _expectColumn(mahasiswa[nama], type: 'TEXT', notNull: 1);
        }

        final mataKuliah = await _tableInfo(db, 'mata_kuliah');
        expect(mataKuliah.keys, [
          'id',
          'kode_mata_kuliah',
          'nama_mata_kuliah',
          'nama_dosen',
          'sks',
          'semester',
        ]);
        _expectColumn(mataKuliah['id'], type: 'INTEGER', primaryKey: 1);
        for (final nama in [
          'kode_mata_kuliah',
          'nama_mata_kuliah',
          'nama_dosen',
          'semester',
        ]) {
          _expectColumn(mataKuliah[nama], type: 'TEXT', notNull: 1);
        }
        _expectColumn(
          mataKuliah['sks'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '3',
        );
        expect(mataKuliah['semester']!['dflt_value'], "''");

        final tugas = await _tableInfo(db, 'tugas');
        expect(tugas.keys, [
          'id',
          'mata_kuliah_id',
          'judul_tugas',
          'deskripsi',
          'tenggat',
          'status',
          'selesai_pada',
          'pengingat_aktif',
          'notifikasi_dibaca',
        ]);
        _expectColumn(tugas['id'], type: 'INTEGER', primaryKey: 1);
        _expectColumn(tugas['mata_kuliah_id'], type: 'INTEGER', notNull: 1);
        for (final nama in ['judul_tugas', 'deskripsi', 'tenggat']) {
          _expectColumn(tugas[nama], type: 'TEXT', notNull: 1);
        }
        _expectColumn(
          tugas['status'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '0',
        );
        _expectColumn(tugas['selesai_pada'], type: 'TEXT', notNull: 0);
        _expectColumn(
          tugas['pengingat_aktif'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '1',
        );
        _expectColumn(
          tugas['notifikasi_dibaca'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '0',
        );

        final pengaturan = await _tableInfo(db, 'pengaturan_pengingat');
        expect(pengaturan.keys, [
          'id',
          'pengingat_aktif',
          'jam_sebelum',
          'diperbarui_pada',
        ]);
        _expectColumn(pengaturan['id'], type: 'INTEGER', primaryKey: 1);
        _expectColumn(
          pengaturan['pengingat_aktif'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '1',
        );
        _expectColumn(
          pengaturan['jam_sebelum'],
          type: 'INTEGER',
          notNull: 1,
          defaultValue: '24',
        );
        _expectColumn(pengaturan['diperbarui_pada'], type: 'TEXT', notNull: 1);
      },
    );

    test('membuat tiga index untuk query tugas', () async {
      final indexes = await db.rawQuery('PRAGMA index_list(tugas)');
      final names = indexes.map((row) => row['name']).toSet();

      expect(
        names,
        containsAll([
          'idx_tugas_mata_kuliah',
          'idx_tugas_status_tenggat',
          'idx_tugas_tenggat',
        ]),
      );
      expect(await _indexColumns(db, 'idx_tugas_mata_kuliah'), [
        'mata_kuliah_id',
      ]);
      expect(await _indexColumns(db, 'idx_tugas_status_tenggat'), [
        'status',
        'tenggat',
      ]);
      expect(await _indexColumns(db, 'idx_tugas_tenggat'), ['tenggat']);
    });

    test('mendefinisikan foreign key tugas ke mata kuliah', () async {
      final foreignKeys = await db.rawQuery('PRAGMA foreign_key_list(tugas)');

      expect(foreignKeys, hasLength(1));
      final foreignKey = foreignKeys.single;
      expect(foreignKey['table'], 'mata_kuliah');
      expect(foreignKey['from'], 'mata_kuliah_id');
      expect(foreignKey['to'], 'id');
      expect(foreignKey['on_update'], 'CASCADE');
      expect(foreignKey['on_delete'], 'RESTRICT');
    });
  });

  group('seed awal dan nilai default database', () {
    test('mengisi empat mata kuliah awal sesuai data seed', () async {
      final rows = await db.query('mata_kuliah', orderBy: 'id ASC');
      expect(rows, hasLength(4));

      const expected = [
        {
          'kode': 'TRPL201',
          'nama': 'Pemrograman Mobile',
          'dosen': 'Dosen Pemrograman Mobile',
        },
        {'kode': 'TRPL202', 'nama': 'Basis Data', 'dosen': 'Dosen Basis Data'},
        {
          'kode': 'TRPL203',
          'nama': 'Metodologi Perangkat Lunak',
          'dosen': 'Dosen Metodologi Perangkat Lunak',
        },
        {
          'kode': 'TRPL204',
          'nama': 'Interoperabilitas',
          'dosen': 'Dosen Interoperabilitas',
        },
      ];

      for (var i = 0; i < expected.length; i++) {
        final row = rows[i];
        expect(row['kode_mata_kuliah'], expected[i]['kode']);
        expect(row['nama_mata_kuliah'], expected[i]['nama']);
        expect(row['nama_dosen'], expected[i]['dosen']);
        expect(row['sks'], 3);
        expect(row['semester'], 'Ganjil 2026');
      }
    });

    test(
      'mengisi pengaturan pengingat default dan tabel lain kosong',
      () async {
        final pengaturan = await db.query('pengaturan_pengingat');
        expect(pengaturan, hasLength(1));

        final row = pengaturan.single;
        expect(row['id'], 1);
        expect(row['pengingat_aktif'], 1);
        expect(row['jam_sebelum'], 24);
        expect(DateTime.tryParse(row['diperbarui_pada'] as String), isNotNull);

        expect(await db.query('mahasiswa'), isEmpty);
        expect(await db.query('tugas'), isEmpty);
      },
    );

    test(
      'menerapkan nilai default dan CHECK constraint pada data baru',
      () async {
        final mataKuliahId = await db.insert('mata_kuliah', {
          'kode_mata_kuliah': 'UJI101',
          'nama_mata_kuliah': 'Mata Kuliah Uji',
          'nama_dosen': 'Dosen Uji',
        });

        final mataKuliah = (await db.query(
          'mata_kuliah',
          where: 'id = ?',
          whereArgs: [mataKuliahId],
        )).single;
        expect(mataKuliah['sks'], 3);
        expect(mataKuliah['semester'], '');

        final tugasId = await db.insert('tugas', {
          'mata_kuliah_id': mataKuliahId,
          'judul_tugas': 'Tugas Uji Default',
          'deskripsi': 'Menguji nilai default',
          'tenggat': DateTime(2026, 12, 20).toIso8601String(),
        });

        final tugas = (await db.query(
          'tugas',
          where: 'id = ?',
          whereArgs: [tugasId],
        )).single;
        expect(tugas['status'], 0);
        expect(tugas['selesai_pada'], isNull);
        expect(tugas['pengingat_aktif'], 1);
        expect(tugas['notifikasi_dibaca'], 0);

        await expectLater(
          db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'UJI102',
            'nama_mata_kuliah': 'SKS Tidak Valid',
            'nama_dosen': 'Dosen Uji',
            'sks': 0,
          }),
          throwsA(isA<DatabaseException>()),
        );

        await expectLater(
          db.insert('tugas', {
            'mata_kuliah_id': mataKuliahId,
            'judul_tugas': 'Status Tidak Valid',
            'deskripsi': '',
            'tenggat': DateTime(2026, 12, 20).toIso8601String(),
            'status': 2,
          }),
          throwsA(isA<DatabaseException>()),
        );

        await expectLater(
          db.insert('pengaturan_pengingat', {
            'id': 2,
            'pengingat_aktif': 1,
            'jam_sebelum': 24,
            'diperbarui_pada': DateTime(2026, 12, 20).toIso8601String(),
          }),
          throwsA(isA<DatabaseException>()),
        );
      },
    );
  });
}

Future<Map<String, Map<String, Object?>>> _tableInfo(
  Database db,
  String table,
) async {
  final rows = await db.rawQuery('PRAGMA table_info($table)');
  return {
    for (final row in rows)
      row['name'] as String: Map<String, Object?>.from(row),
  };
}

Future<List<String>> _indexColumns(Database db, String index) async {
  final rows = await db.rawQuery('PRAGMA index_info($index)');
  final sorted = [...rows]
    ..sort((a, b) => (a['seqno'] as int).compareTo(b['seqno'] as int));

  return sorted.map((row) => row['name'] as String).toList();
}

void _expectColumn(
  Map<String, Object?>? column, {
  required String type,
  int? notNull,
  int? primaryKey,
  String? defaultValue,
}) {
  expect(column, isNotNull);
  expect(column!['type'], type);
  if (notNull != null) {
    expect(column['notnull'], notNull);
  }
  if (primaryKey != null) {
    expect(column['pk'], primaryKey);
  }
  if (defaultValue != null) {
    expect(column['dflt_value'], defaultValue);
  }
}
