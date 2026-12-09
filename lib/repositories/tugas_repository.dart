
import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/tugas.dart';

class TugasRingkasan {
  final int total;
  final int selesai;
  final int belumSelesai;
  final int terlambat;

  const TugasRingkasan({
    this.total = 0,
    this.selesai = 0,
    this.belumSelesai = 0,
    this.terlambat = 0,
  });
}

class TugasRepository {
  final AppDatabase _appDatabase;

  TugasRepository({
    AppDatabase? appDatabase,
  }) : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db async {
    return await _appDatabase.database;
  }

  // CREATE
  Future<int> tambahTugas(Tugas tugas) async {
    final db = await _db;

    return await db.insert(
      'tugas',
      tugas.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // READ: Semua tugas beserta nama mata kuliah.
  Future<List<Tugas>> getAllTugas() async {
    final db = await _db;

    final hasil = await db.rawQuery('''
      SELECT
        tugas.*,
        mata_kuliah.nama_mata_kuliah,
        mata_kuliah.kode_mata_kuliah
      FROM tugas
      INNER JOIN mata_kuliah
        ON tugas.mata_kuliah_id = mata_kuliah.id
      ORDER BY tugas.tenggat ASC
    ''');

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Berdasarkan ID.
  Future<Tugas?> getTugasById(int id) async {
    final db = await _db;

    final hasil = await db.query(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (hasil.isEmpty) return null;

    return Tugas.fromMap(hasil.first);
  }

  // READ: Berdasarkan mata kuliah.
  Future<List<Tugas>> getTugasByMataKuliah(
    int mataKuliahId,
  ) async {
    final db = await _db;

    final hasil = await db.rawQuery('''
      SELECT
        tugas.*,
        mata_kuliah.nama_mata_kuliah,
        mata_kuliah.kode_mata_kuliah
      FROM tugas
      INNER JOIN mata_kuliah
        ON tugas.mata_kuliah_id = mata_kuliah.id
      WHERE tugas.mata_kuliah_id = ?
      ORDER BY tugas.tenggat ASC
    ''', [mataKuliahId]);

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Berdasarkan status.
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

  // UPDATE: Seluruh data tugas.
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

  // UPDATE: Status tugas.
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

  // DELETE.
  Future<int> hapusTugas(int id) async {
    final db = await _db;

    return await db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // READ: Mengambil seluruh tugas beserta nama dan kode mata kuliahnya.
  Future<List<Tugas>> getAllTugasWithMataKuliah() {
    return cariDanFilterTugas();
  }

  // READ: Mencari dan memfilter tugas dengan JOIN ke tabel mata_kuliah.
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    DateTime? sekarang,
  }) async {
    final db = await _db;
    final conditions = <String>[];
    final args = <Object?>[];

    final kataKunci = keyword?.trim() ?? '';
    if (kataKunci.isNotEmpty) {
      final pola = '%$kataKunci%';
      conditions.add(
        '(t.judul_tugas LIKE ? OR t.deskripsi LIKE ? OR mk.nama_mata_kuliah LIKE ?)',
      );
      args.addAll([pola, pola, pola]);
    }

    if (mataKuliahId != null) {
      conditions.add('t.mata_kuliah_id = ?');
      args.add(mataKuliahId);
    }

    if (hanyaTerlambat == true) {
      conditions.add('t.status = 0 AND t.tenggat < ?');
      args.add((sekarang ?? DateTime.now()).toIso8601String());
    } else if (selesai != null) {
      conditions.add('t.status = ?');
      args.add(selesai ? 1 : 0);
    }

    final whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      LEFT JOIN mata_kuliah mk ON t.mata_kuliah_id = mk.id
      $whereClause
      ORDER BY t.status ASC, t.tenggat ASC
    ''', args);

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Mengambil ringkasan jumlah tugas untuk dashboard/header.
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final db = await _db;
    final batas = (sekarang ?? DateTime.now()).toIso8601String();

    final hasil = await db.rawQuery('''
      SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END), 0) AS selesai,
        COALESCE(SUM(CASE WHEN status = 0 THEN 1 ELSE 0 END), 0) AS belum_selesai,
        COALESCE(SUM(CASE WHEN status = 0 AND tenggat < ? THEN 1 ELSE 0 END), 0) AS terlambat
      FROM tugas
    ''', [batas]);

    if (hasil.isEmpty) {
      return const TugasRingkasan();
    }

    final row = hasil.first;
    return TugasRingkasan(
      total: (row['total'] as num?)?.toInt() ?? 0,
      selesai: (row['selesai'] as num?)?.toInt() ?? 0,
      belumSelesai: (row['belum_selesai'] as num?)?.toInt() ?? 0,
      terlambat: (row['terlambat'] as num?)?.toInt() ?? 0,
    );
  }
}
