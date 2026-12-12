import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const String databaseName = 'pengelola_tugas.db';
  static const int databaseVersion = 4;

  // Singleton agar aplikasi menggunakan satu pengelola database.
  AppDatabase._internal() : _customPath = null;

  @visibleForTesting
  AppDatabase.withPath(String path) : _customPath = path;

  static final AppDatabase instance = AppDatabase._internal();

  final String? _customPath;
  Database? _instanceDatabase;
  static Database? _sharedDatabase;

  // Mengakses database.
  Future<Database> get database async {
    if (_customPath != null) {
      if (_instanceDatabase != null && _instanceDatabase!.isOpen) {
        return _instanceDatabase!;
      }
      _instanceDatabase = await _initDatabase();
      return _instanceDatabase!;
    }

    if (_sharedDatabase != null && _sharedDatabase!.isOpen) {
      return _sharedDatabase!;
    }

    _sharedDatabase = await _initDatabase();
    return _sharedDatabase!;
  }

  /// Menutup koneksi database aktif dan mereset cache instance.
  Future<void> close() async {
    if (_customPath != null) {
      if (_instanceDatabase != null && _instanceDatabase!.isOpen) {
        await _instanceDatabase!.close();
      }
      _instanceDatabase = null;
      return;
    }

    if (_sharedDatabase != null && _sharedDatabase!.isOpen) {
      await _sharedDatabase!.close();
    }
    _sharedDatabase = null;
  }

  // Membuat atau membuka database.
  Future<Database> _initDatabase() async {
    final path =
        _customPath ?? join(await getDatabasesPath(), databaseName);

    return await openDatabase(
      path,
      version: databaseVersion,
      // Mengaktifkan foreign key pada setiap koneksi.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      // sqflite otomatis membungkus onCreate & onUpgrade dalam transaksi.
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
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
        sks INTEGER NOT NULL DEFAULT 3 CHECK (sks > 0),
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
        status INTEGER NOT NULL DEFAULT 0
          CHECK (status IN (0, 1)),
        selesai_pada TEXT,
        pengingat_aktif INTEGER NOT NULL DEFAULT 1
          CHECK (pengingat_aktif IN (0, 1)),
        notifikasi_dibaca INTEGER NOT NULL DEFAULT 0
          CHECK (notifikasi_dibaca IN (0, 1)),
        FOREIGN KEY (mata_kuliah_id)
          REFERENCES mata_kuliah (id)
          ON UPDATE CASCADE
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE pengaturan_pengingat (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        pengingat_aktif INTEGER NOT NULL DEFAULT 1
          CHECK (pengingat_aktif IN (0, 1)),
        jam_sebelum INTEGER NOT NULL DEFAULT 24
          CHECK (jam_sebelum > 0),
        diperbarui_pada TEXT NOT NULL
      )
    ''');

    await _createIndexes(db);
    await _seedPengaturanPengingat(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _migrateV1ToV2(db);
    }
    if (oldVersion < 3) {
      await _migrateV2ToV3(db);
    }
    if (oldVersion < 4) {
      await _migrateV3ToV4(db);
    }
  }

  Future<void> _migrateV1ToV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mahasiswa (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nim TEXT NOT NULL,
        nama_kampus TEXT NOT NULL,
        dibuat_pada TEXT NOT NULL,
        diperbarui_pada TEXT NOT NULL
      )
    ''');

    await _addColumnIfMissing(
      db,
      tableName: 'mata_kuliah',
      columnName: 'sks',
      definition: 'INTEGER NOT NULL DEFAULT 3',
    );
    await _addColumnIfMissing(
      db,
      tableName: 'mata_kuliah',
      columnName: 'semester',
      definition: "TEXT NOT NULL DEFAULT ''",
    );

    await _addColumnIfMissing(
      db,
      tableName: 'tugas',
      columnName: 'selesai_pada',
      definition: 'TEXT',
    );
    await _addColumnIfMissing(
      db,
      tableName: 'tugas',
      columnName: 'pengingat_aktif',
      definition: 'INTEGER NOT NULL DEFAULT 1',
    );
    await _addColumnIfMissing(
      db,
      tableName: 'tugas',
      columnName: 'notifikasi_dibaca',
      definition: 'INTEGER NOT NULL DEFAULT 0',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pengaturan_pengingat (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        pengingat_aktif INTEGER NOT NULL DEFAULT 1
          CHECK (pengingat_aktif IN (0, 1)),
        jam_sebelum INTEGER NOT NULL DEFAULT 24
          CHECK (jam_sebelum > 0),
        diperbarui_pada TEXT NOT NULL
      )
    ''');

    await _createIndexes(db);
    await _seedPengaturanPengingat(db);
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_tugas_mata_kuliah
      ON tugas (mata_kuliah_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_tugas_status_tenggat
      ON tugas (status, tenggat)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_tugas_tenggat
      ON tugas (tenggat)
    ''');
  }

  Future<void> _addColumnIfMissing(
    Database db, {
    required String tableName,
    required String columnName,
    required String definition,
  }) async {
    final columns = await db.rawQuery('PRAGMA table_info($tableName)');
    final exists = columns.any((col) => col['name'] == columnName);
    if (!exists) {
      await db.execute(
        'ALTER TABLE $tableName ADD COLUMN $columnName $definition',
      );
    }
  }

  Future<void> _seedPengaturanPengingat(Database db) async {
    await db.insert(
      'pengaturan_pengingat',
      {
        'id': 1,
        'pengingat_aktif': 1,
        'jam_sebelum': 24,
        'diperbarui_pada': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Membersihkan data mata kuliah seed bawaan versi lama secara selektif
  /// (baik yang memiliki semester `'Ganjil 2026'` maupun `''` dari skema awal)
  /// tanpa menghapus mata kuliah buatan pengguna maupun yang memiliki tugas.
  Future<void> _migrateV2ToV3(Database db) async {
    await _hapusMataKuliahSeedTanpaTugas(db);
  }

  Future<void> _migrateV3ToV4(Database db) async {
    await _hapusMataKuliahSeedTanpaTugas(db);
  }

  Future<void> _hapusMataKuliahSeedTanpaTugas(Database db) async {
    const legacySeedCourses = [
      (
        kode: 'TRPL201',
        nama: 'Pemrograman Mobile',
        dosen: 'Dosen Pemrograman Mobile',
        sks: 3,
      ),
      (
        kode: 'TRPL202',
        nama: 'Basis Data',
        dosen: 'Dosen Basis Data',
        sks: 3,
      ),
      (
        kode: 'TRPL203',
        nama: 'Metodologi Perangkat Lunak',
        dosen: 'Dosen Metodologi Perangkat Lunak',
        sks: 3,
      ),
      (
        kode: 'TRPL204',
        nama: 'Interoperabilitas',
        dosen: 'Dosen Interoperabilitas',
        sks: 3,
      ),
    ];

    for (final seed in legacySeedCourses) {
      final matches = await db.query(
        'mata_kuliah',
        columns: ['id'],
        where:
            "kode_mata_kuliah = ? AND nama_mata_kuliah = ? AND nama_dosen = ? AND sks = ? AND semester IN ('', 'Ganjil 2026')",
        whereArgs: [
          seed.kode,
          seed.nama,
          seed.dosen,
          seed.sks,
        ],
      );

      for (final row in matches) {
        final mkId = (row['id'] as num).toInt();
        final countResult = await db.rawQuery(
          'SELECT COUNT(*) AS total FROM tugas WHERE mata_kuliah_id = ?',
          [mkId],
        );
        final totalTugas = Sqflite.firstIntValue(countResult) ?? 0;
        if (totalTugas == 0) {
          await db.delete(
            'mata_kuliah',
            where: 'id = ?',
            whereArgs: [mkId],
          );
        }
      }
    }
  }
}
