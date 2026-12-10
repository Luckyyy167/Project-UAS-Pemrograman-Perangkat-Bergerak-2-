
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
    _validasiMataKuliah(mataKuliah);
    final db = await _db;

    final data = mataKuliah.copyWith(
      kodeMataKuliah: mataKuliah.kodeMataKuliah.trim(),
      namaMataKuliah: mataKuliah.namaMataKuliah.trim(),
      namaDosen: mataKuliah.namaDosen.trim(),
      semester: mataKuliah.semester.trim(),
    );

    return await db.insert(
      'mata_kuliah',
      data.toMap(),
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

  // READ: Mencari mata kuliah berdasarkan nama, kode, atau dosen.
  Future<List<MataKuliah>> cariMataKuliah(String keyword) async {
    final kataKunci = keyword.trim();
    if (kataKunci.isEmpty) {
      return getAllMataKuliah();
    }

    final db = await _db;
    final pola = '%$kataKunci%';

    final hasil = await db.query(
      'mata_kuliah',
      where:
          'nama_mata_kuliah LIKE ? OR kode_mata_kuliah LIKE ? OR nama_dosen LIKE ?',
      whereArgs: [pola, pola, pola],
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

  /// Menghitung jumlah tugas yang berelasi dengan mata kuliah ini.
  Future<int> countTugasByMataKuliah(int id) async {
    final db = await _db;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tugas WHERE mata_kuliah_id = ?',
      [id],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  // UPDATE: Mengubah data mata kuliah.
  Future<int> ubahMataKuliah(MataKuliah mataKuliah) async {
    if (mataKuliah.id == null) {
      throw ArgumentError('ID mata kuliah tidak boleh kosong');
    }
    _validasiMataKuliah(mataKuliah);

    final db = await _db;
    final data = mataKuliah.copyWith(
      kodeMataKuliah: mataKuliah.kodeMataKuliah.trim(),
      namaMataKuliah: mataKuliah.namaMataKuliah.trim(),
      namaDosen: mataKuliah.namaDosen.trim(),
      semester: mataKuliah.semester.trim(),
    );

    return await db.update(
      'mata_kuliah',
      data.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [mataKuliah.id],
    );
  }

  // DELETE: Menghapus mata kuliah dengan menjaga integritas relasi tugas.
  Future<int> hapusMataKuliah(
    int id, {
    bool hapusTugasTerkait = false,
  }) async {
    final db = await _db;

    if (hapusTugasTerkait) {
      return await db.transaction((txn) async {
        await txn.delete(
          'tugas',
          where: 'mata_kuliah_id = ?',
          whereArgs: [id],
        );
        return await txn.delete(
          'mata_kuliah',
          where: 'id = ?',
          whereArgs: [id],
        );
      });
    }

    final jumlahTugas = await countTugasByMataKuliah(id);
    if (jumlahTugas > 0) {
      throw StateError(
        'Mata kuliah masih memiliki $jumlahTugas tugas terkait.',
      );
    }

    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  void _validasiMataKuliah(MataKuliah mataKuliah) {
    if (mataKuliah.kodeMataKuliah.trim().isEmpty) {
      throw ArgumentError('Kode mata kuliah tidak boleh kosong.');
    }
    if (mataKuliah.namaMataKuliah.trim().isEmpty) {
      throw ArgumentError('Nama mata kuliah tidak boleh kosong.');
    }
    if (mataKuliah.namaDosen.trim().isEmpty) {
      throw ArgumentError('Nama dosen pengampu tidak boleh kosong.');
    }
    if (mataKuliah.sks <= 0) {
      throw ArgumentError('Jumlah SKS harus lebih dari 0.');
    }
  }
}
