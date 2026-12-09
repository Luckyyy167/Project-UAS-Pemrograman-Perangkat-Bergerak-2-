import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  // Singleton agar aplikasi menggunakan satu pengelola database.
  AppDatabase._internal();

  static final AppDatabase instance = AppDatabase._internal();

  static Database? _database;

  // Mengakses database.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Membuat atau membuka database.
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'pengelola_tugas.db');

    return await openDatabase(
      path,
      version: 1,

      // Mengaktifkan foreign key.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onOpen: (db) async {
        final result = await db.rawQuery(
          'SELECT COUNT(*) AS total FROM mata_kuliah',
        );

        final total = Sqflite.firstIntValue(result) ?? 0;

        if (total == 0) {
          await db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'TRPL201',
            'nama_mata_kuliah': 'Pemrograman Mobile',
            'nama_dosen': 'Dosen Pemrograman Mobile',
          });

          await db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'TRPL202',
            'nama_mata_kuliah': 'Basis Data',
            'nama_dosen': 'Dosen Basis Data',
          });

          await db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'TRPL203',
            'nama_mata_kuliah': 'Metodologi Perangkat Lunak',
            'nama_dosen': 'Dosen Metodologi Perangkat Lunak',
          });

          await db.insert('mata_kuliah', {
            'kode_mata_kuliah': 'TRPL204',
            'nama_mata_kuliah': 'Interoperabilitas',
            'nama_dosen': 'Dosen Interoperabilitas',
          });
        }
      },

      // Membuat tabel pertama kali.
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

        // Mempercepat pencarian tugas berdasarkan mata kuliah.
        await db.execute('''
          CREATE INDEX idx_tugas_mata_kuliah
          ON tugas (mata_kuliah_id)
        ''');
        // Data awal mata kuliah.
        await db.insert('mata_kuliah', {
          'kode_mata_kuliah': 'TRPL201',
          'nama_mata_kuliah': 'Pemrograman Mobile',
          'nama_dosen': 'Dosen Pemrograman Mobile',
        });

        await db.insert('mata_kuliah', {
          'kode_mata_kuliah': 'TRPL202',
          'nama_mata_kuliah': 'Basis Data',
          'nama_dosen': 'Dosen Basis Data',
        });

        await db.insert('mata_kuliah', {
          'kode_mata_kuliah': 'TRPL203',
          'nama_mata_kuliah': 'Metodologi Perangkat Lunak',
          'nama_dosen': 'Dosen Metodologi Perangkat Lunak',
        });

        await db.insert('mata_kuliah', {
          'kode_mata_kuliah': 'TRPL204',
          'nama_mata_kuliah': 'Interoperabilitas',
          'nama_dosen': 'Dosen Interoperabilitas',
        });
      },
    );
  }
}
