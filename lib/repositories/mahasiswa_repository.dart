import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/mahasiswa.dart';

class MahasiswaRepository {
  final AppDatabase _appDatabase;

  MahasiswaRepository({
    AppDatabase? appDatabase,
  }) : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db async {
    return await _appDatabase.database;
  }

  /// Mengecek apakah data profil mahasiswa sudah tersimpan secara lokal.
  Future<bool> sudahLogin() async {
    final db = await _db;
    final hasil = await db.rawQuery('SELECT COUNT(*) AS total FROM mahasiswa');
    final total = Sqflite.firstIntValue(hasil) ?? 0;
    return total > 0;
  }

  /// Mengambil profil mahasiswa aktif (satu profil lokal).
  Future<Mahasiswa?> getProfilMahasiswa() async {
    final db = await _db;
    final hasil = await db.query(
      'mahasiswa',
      orderBy: 'id ASC',
      limit: 1,
    );

    if (hasil.isEmpty) {
      return null;
    }

    return Mahasiswa.fromMap(hasil.first);
  }

  /// Menyimpan profil mahasiswa saat login pertama atau memperbarui profil yang ada.
  Future<int> simpanProfilMahasiswa(
    Mahasiswa mahasiswa, {
    DateTime? waktuSekarang,
  }) async {
    _validasiMahasiswa(mahasiswa);

    final db = await _db;
    final now = waktuSekarang ?? DateTime.now();

    return await db.transaction((txn) async {
      final existing = await txn.query(
        'mahasiswa',
        columns: ['id', 'dibuat_pada'],
        orderBy: 'id ASC',
        limit: 1,
      );

      final data = {
        'nama': mahasiswa.nama.trim(),
        'nim': mahasiswa.nim.trim(),
        'nama_kampus': mahasiswa.namaKampus.trim(),
        'diperbarui_pada': now.toIso8601String(),
      };

      if (existing.isEmpty) {
        return await txn.insert(
          'mahasiswa',
          {
            ...data,
            'dibuat_pada': (mahasiswa.dibuatPada ?? now).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }

      final id = (existing.first['id'] as num).toInt();
      await txn.update(
        'mahasiswa',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
      return id;
    });
  }

  /// Memperbarui profil mahasiswa tanpa membuat akun baru.
  Future<int> ubahProfilMahasiswa(
    Mahasiswa mahasiswa, {
    DateTime? waktuSekarang,
  }) async {
    _validasiMahasiswa(mahasiswa);

    final db = await _db;
    final now = waktuSekarang ?? DateTime.now();

    int? targetId = mahasiswa.id;
    if (targetId == null) {
      final aktif = await getProfilMahasiswa();
      targetId = aktif?.id;
    }

    if (targetId == null) {
      throw StateError('Profil mahasiswa belum tersimpan.');
    }

    return await db.update(
      'mahasiswa',
      {
        'nama': mahasiswa.nama.trim(),
        'nim': mahasiswa.nim.trim(),
        'nama_kampus': mahasiswa.namaKampus.trim(),
        'diperbarui_pada': now.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [targetId],
    );
  }

  /// Menghapus profil mahasiswa berdasarkan ID.
  Future<int> hapusProfilMahasiswa(int id) async {
    final db = await _db;
    return await db.delete(
      'mahasiswa',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static final RegExp _nimDigitRegex = RegExp(r'^\d+$');

  void _validasiMahasiswa(Mahasiswa mahasiswa) {
    final nama = mahasiswa.nama.trim();
    if (nama.isEmpty) {
      throw ArgumentError('Nama mahasiswa tidak boleh kosong.');
    }
    if (nama.length < 2) {
      throw ArgumentError('Nama mahasiswa minimal 2 karakter.');
    }

    final nim = mahasiswa.nim.trim();
    if (nim.isEmpty) {
      throw ArgumentError('NIM tidak boleh kosong.');
    }
    if (!_nimDigitRegex.hasMatch(nim) || nim.length < 5 || nim.length > 20) {
      throw ArgumentError('NIM harus berupa angka 5 sampai 20 digit.');
    }

    final kampus = mahasiswa.namaKampus.trim();
    if (kampus.isEmpty) {
      throw ArgumentError('Nama kampus tidak boleh kosong.');
    }
    if (kampus.length < 3) {
      throw ArgumentError('Nama kampus minimal 3 karakter.');
    }
  }
}
