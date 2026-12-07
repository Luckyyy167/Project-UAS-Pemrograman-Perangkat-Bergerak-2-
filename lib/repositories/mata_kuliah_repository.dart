
import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/mata_kuliah.dart';

class MataKuliahRepository {
  final AppDatabase _appDatabase;

  MataKuliahRepository({
    AppDatabase? appDatabase,
  }) : _appDatabase = appDatabase ?? AppDatabase.instance;

  // Mengambil koneksi database.
  Future<Database> get _db async {
    return await _appDatabase.database;
  }

  // CREATE: Menambahkan mata kuliah.
  Future<int> tambahMataKuliah(MataKuliah mataKuliah) async {
    final db = await _db;

    return await db.insert(
      'mata_kuliah',
      mataKuliah.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // READ: Mengambil seluruh mata kuliah.
  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await _db;

    final hasil = await db.query(
      'mata_kuliah',
      orderBy: 'nama_mata_kuliah ASC',
    );

    return hasil.map((data) => MataKuliah.fromMap(data)).toList();
  }

  // READ: Mengambil mata kuliah berdasarkan ID.
  Future<MataKuliah?> getMataKuliahById(int id) async {
    final db = await _db;

    final hasil = await db.query(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (hasil.isEmpty) {
      return null;
    }

    return MataKuliah.fromMap(hasil.first);
  }

  // UPDATE: Mengubah data mata kuliah.
  Future<int> ubahMataKuliah(MataKuliah mataKuliah) async {
    if (mataKuliah.id == null) {
      throw ArgumentError('ID mata kuliah tidak boleh kosong');
    }

    final db = await _db;

    return await db.update(
      'mata_kuliah',
      mataKuliah.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [mataKuliah.id],
    );
  }

  // DELETE: Menghapus mata kuliah.
  Future<int> hapusMataKuliah(int id) async {
    final db = await _db;

    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
