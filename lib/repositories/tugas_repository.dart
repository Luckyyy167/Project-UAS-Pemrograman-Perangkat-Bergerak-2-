
import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/tugas.dart';

class TugasRepository {
  final AppDatabase _appDatabase;

  TugasRepository({
    AppDatabase? appDatabase,
  }) : _appDatabase = appDatabase ?? AppDatabase.instance;

  // Mengambil koneksi database.
  Future<Database> get _db async {
    return await _appDatabase.database;
  }

  // CREATE: Menambahkan tugas.
  Future<int> tambahTugas(Tugas tugas) async {
    final db = await _db;

    return await db.insert(
      'tugas',
      tugas.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // READ: Mengambil seluruh tugas.
  Future<List<Tugas>> getAllTugas() async {
    final db = await _db;

    final hasil = await db.query(
      'tugas',
      orderBy: 'tenggat ASC',
    );

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Mengambil tugas berdasarkan ID.
  Future<Tugas?> getTugasById(int id) async {
    final db = await _db;

    final hasil = await db.query(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (hasil.isEmpty) {
      return null;
    }

    return Tugas.fromMap(hasil.first);
  }

  // READ: Mengambil tugas berdasarkan mata kuliah.
  Future<List<Tugas>> getTugasByMataKuliah(
      int mataKuliahId,
      ) async {
    final db = await _db;

    final hasil = await db.query(
      'tugas',
      where: 'mata_kuliah_id = ?',
      whereArgs: [mataKuliahId],
      orderBy: 'tenggat ASC',
    );

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Mengambil tugas berdasarkan status.
  Future<List<Tugas>> getTugasByStatus(bool selesai) async {
    final db = await _db;

    final hasil = await db.query(
      'tugas',
      where: 'status = ?',
      whereArgs: [selesai ? 1 : 0],
      orderBy: 'tenggat ASC',
    );

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // UPDATE: Mengubah seluruh data tugas.
  Future<int> ubahTugas(Tugas tugas) async {
    if (tugas.id == null) {
      throw ArgumentError('ID tugas tidak boleh kosong');
    }

    final db = await _db;

    return await db.update(
      'tugas',
      tugas.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [tugas.id],
    );
  }

  // UPDATE: Mengubah status tugas.
  Future<int> ubahStatusTugas(
      int id,
      bool selesai,
      ) async {
    final db = await _db;

    return await db.update(
      'tugas',
      {'status': selesai ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: Menghapus tugas.
  Future<int> hapusTugas(int id) async {
    final db = await _db;

    return await db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
