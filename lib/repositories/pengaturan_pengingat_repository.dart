import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/pengaturan_pengingat.dart';

class PengaturanPengingatRepository {
  final AppDatabase _appDatabase;

  PengaturanPengingatRepository({
    AppDatabase? appDatabase,
  }) : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db async {
    return await _appDatabase.database;
  }

  /// Mengambil pengaturan pengingat lokal (id = 1). Membuat default jika belum ada.
  Future<PengaturanPengingat> getPengaturan() async {
    final db = await _db;
    final hasil = await db.query(
      'pengaturan_pengingat',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (hasil.isNotEmpty) {
      return PengaturanPengingat.fromMap(hasil.first);
    }

    final defaultPengaturan = PengaturanPengingat(
      id: 1,
      pengingatAktif: true,
      jamSebelum: 24,
      diperbaruiPada: DateTime.now(),
    );
    await db.insert(
      'pengaturan_pengingat',
      defaultPengaturan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return defaultPengaturan;
  }

  /// Menyimpan pengaturan pengingat lokal.
  Future<int> simpanPengaturan(
    PengaturanPengingat pengaturan, {
    DateTime? waktuSekarang,
  }) async {
    if (pengaturan.jamSebelum <= 0) {
      throw ArgumentError('Jendela waktu pengingat harus lebih dari 0 jam.');
    }

    final db = await _db;
    final data = pengaturan.copyWith(id: 1).toMap(waktuSekarang: waktuSekarang);

    return await db.insert(
      'pengaturan_pengingat',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Mengaktifkan atau menonaktifkan pengingat otomatis H-1.
  Future<int> setPengingatOtomatisAktif(
    bool aktif, {
    DateTime? waktuSekarang,
  }) async {
    final saatIni = await getPengaturan();
    return simpanPengaturan(
      saatIni.copyWith(pengingatAktif: aktif),
      waktuSekarang: waktuSekarang,
    );
  }
}
