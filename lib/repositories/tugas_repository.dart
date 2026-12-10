
import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/pengaturan_pengingat.dart';
import '../models/statistik_tugas.dart';
import '../models/tugas.dart';
import 'mata_kuliah_repository.dart';
import 'pengaturan_pengingat_repository.dart';

enum UrutanTugas {
  tenggatTerdekat,
  tenggatTerjauh,
  judulAsc,
  terbaru,
}

class TugasRingkasan {
  final int total;
  final int selesai;
  final int belumSelesai;
  final int terlambat;
  final int belumTerlambat;

  const TugasRingkasan({
    this.total = 0,
    this.selesai = 0,
    this.belumSelesai = 0,
    this.terlambat = 0,
    this.belumTerlambat = 0,
  });

  double get persentaseSelesai => total == 0 ? 0.0 : (selesai / total) * 100;
  double get persentaseBelum =>
      total == 0 ? 0.0 : (belumTerlambat / total) * 100;
  double get persentaseTerlambat =>
      total == 0 ? 0.0 : (terlambat / total) * 100;
  int get persenSelesaiBulat => persentaseSelesai.round();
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
    if (tugas.judulTugas.trim().isEmpty) {
      throw ArgumentError('Judul tugas tidak boleh kosong.');
    }
    if (tugas.mataKuliahId <= 0) {
      throw ArgumentError('Mata kuliah harus dipilih.');
    }

    final db = await _db;
    final data = tugas.copyWith(
      judulTugas: tugas.judulTugas.trim(),
      deskripsi: tugas.deskripsi.trim(),
      selesaiPada:
          tugas.selesai ? (tugas.selesaiPada ?? DateTime.now()) : null,
      clearSelesaiPada: !tugas.selesai,
    );

    return await db.insert(
      'tugas',
      data.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // READ: Semua tugas beserta nama dan kode mata kuliah.
  Future<List<Tugas>> getAllTugas() async {
    final db = await _db;

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      INNER JOIN mata_kuliah mk
        ON t.mata_kuliah_id = mk.id
      ORDER BY t.tenggat ASC
    ''');

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Berdasarkan ID beserta relasi mata kuliah.
  Future<Tugas?> getTugasById(int id) async {
    final db = await _db;

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      LEFT JOIN mata_kuliah mk
        ON t.mata_kuliah_id = mk.id
      WHERE t.id = ?
      LIMIT 1
    ''', [id]);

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
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      INNER JOIN mata_kuliah mk
        ON t.mata_kuliah_id = mk.id
      WHERE t.mata_kuliah_id = ?
      ORDER BY t.tenggat ASC
    ''', [mataKuliahId]);

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // READ: Berdasarkan status beserta nama dan kode mata kuliah.
  Future<List<Tugas>> getTugasByStatus(bool selesai) async {
    final db = await _db;

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      INNER JOIN mata_kuliah mk
        ON t.mata_kuliah_id = mk.id
      WHERE t.status = ?
      ORDER BY t.tenggat ASC
    ''', [selesai ? 1 : 0]);

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  // UPDATE: Seluruh data tugas.
  Future<int> ubahTugas(Tugas tugas) async {
    if (tugas.id == null) {
      throw ArgumentError('ID tugas tidak boleh kosong');
    }
    if (tugas.judulTugas.trim().isEmpty) {
      throw ArgumentError('Judul tugas tidak boleh kosong.');
    }
    if (tugas.mataKuliahId <= 0) {
      throw ArgumentError('Mata kuliah harus dipilih.');
    }

    final db = await _db;
    final data = tugas.copyWith(
      judulTugas: tugas.judulTugas.trim(),
      deskripsi: tugas.deskripsi.trim(),
      selesaiPada:
          tugas.selesai ? (tugas.selesaiPada ?? DateTime.now()) : null,
      clearSelesaiPada: !tugas.selesai,
    );

    return await db.update(
      'tugas',
      data.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [tugas.id],
    );
  }

  // UPDATE: Status tugas beserta stempel waktu selesai.
  Future<int> ubahStatusTugas(
    int id,
    bool selesai, {
    DateTime? waktuSelesai,
  }) async {
    final db = await _db;
    final selesaiPada =
        selesai ? (waktuSelesai ?? DateTime.now()).toIso8601String() : null;

    return await db.update(
      'tugas',
      {
        'status': selesai ? 1 : 0,
        'selesai_pada': selesaiPada,
        'notifikasi_dibaca': selesai ? 1 : 0,
      },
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

  // READ: Mencari, memfilter, dan mengurutkan tugas dengan JOIN ke tabel mata_kuliah.
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async {
    final db = await _db;
    final conditions = <String>[];
    final args = <Object?>[];

    final kataKunci = keyword?.trim() ?? '';
    if (kataKunci.isNotEmpty) {
      final pola = '%$kataKunci%';
      conditions.add(
        '(t.judul_tugas LIKE ? OR t.deskripsi LIKE ? OR mk.nama_mata_kuliah LIKE ? OR mk.kode_mata_kuliah LIKE ?)',
      );
      args.addAll([pola, pola, pola, pola]);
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
      if (!selesai && kecualikanTerlambat) {
        conditions.add('t.tenggat >= ?');
        args.add((sekarang ?? DateTime.now()).toIso8601String());
      }
    }

    final whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    final orderByClause = switch (urutan) {
      UrutanTugas.tenggatTerdekat => 'ORDER BY t.status ASC, t.tenggat ASC',
      UrutanTugas.tenggatTerjauh => 'ORDER BY t.status ASC, t.tenggat DESC',
      UrutanTugas.judulAsc =>
        'ORDER BY t.judul_tugas COLLATE NOCASE ASC, t.tenggat ASC',
      UrutanTugas.terbaru => 'ORDER BY t.id DESC',
    };

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      LEFT JOIN mata_kuliah mk ON t.mata_kuliah_id = mk.id
      $whereClause
      $orderByClause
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
        COALESCE(SUM(CASE WHEN status = 0 AND tenggat < ? THEN 1 ELSE 0 END), 0) AS terlambat,
        COALESCE(SUM(CASE WHEN status = 0 AND tenggat >= ? THEN 1 ELSE 0 END), 0) AS belum_terlambat
      FROM tugas
    ''', [batas, batas]);

    if (hasil.isEmpty) {
      return const TugasRingkasan();
    }

    final row = hasil.first;
    return TugasRingkasan(
      total: (row['total'] as num?)?.toInt() ?? 0,
      selesai: (row['selesai'] as num?)?.toInt() ?? 0,
      belumSelesai: (row['belum_selesai'] as num?)?.toInt() ?? 0,
      terlambat: (row['terlambat'] as num?)?.toInt() ?? 0,
      belumTerlambat: (row['belum_terlambat'] as num?)?.toInt() ?? 0,
    );
  }

  /// Query total seluruh tugas di SQLite.
  Future<int> getTotalTugas() async {
    final db = await _db;
    final hasil = await db.rawQuery('SELECT COUNT(*) AS total FROM tugas');
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Query jumlah tugas belum selesai (opsional hanya yang belum terlewat).
  Future<int> getJumlahTugasBelumSelesai({
    bool kecualikanTerlambat = false,
    DateTime? sekarang,
  }) async {
    final db = await _db;
    if (!kecualikanTerlambat) {
      final hasil = await db.rawQuery(
        'SELECT COUNT(*) AS total FROM tugas WHERE status = 0',
      );
      return Sqflite.firstIntValue(hasil) ?? 0;
    }

    final batas = (sekarang ?? DateTime.now()).toIso8601String();
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tugas WHERE status = 0 AND tenggat >= ?',
      [batas],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Query jumlah tugas yang sudah selesai.
  Future<int> getJumlahTugasSelesai() async {
    final db = await _db;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tugas WHERE status = 1',
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Query jumlah tugas yang belum selesai dan sudah melewati tenggat.
  Future<int> getJumlahTugasTerlewat({DateTime? sekarang}) async {
    final db = await _db;
    final batas = (sekarang ?? DateTime.now()).toIso8601String();
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tugas WHERE status = 0 AND tenggat < ?',
      [batas],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Query persentase penyelesaian tugas (0.0 - 100.0).
  Future<double> getPersentasePenyelesaian() async {
    final ringkasan = await getRingkasanTugas();
    return ringkasan.persentaseSelesai;
  }

  /// Query agregasi statistik tugas per bulan (YYYY-MM).
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async {
    final db = await _db;
    final now = sekarang ?? DateTime.now();
    final batasTerlambat = now.toIso8601String();
    final jangkar = akhirBulan ?? now;

    final hasil = await db.rawQuery('''
      SELECT
        substr(tenggat, 1, 7) AS periode,
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END), 0) AS selesai,
        COALESCE(SUM(CASE WHEN status = 0 THEN 1 ELSE 0 END), 0) AS belum_selesai,
        COALESCE(SUM(CASE WHEN status = 0 AND tenggat < ? THEN 1 ELSE 0 END), 0) AS terlambat
      FROM tugas
      WHERE length(tenggat) >= 7
      GROUP BY substr(tenggat, 1, 7)
      ORDER BY periode ASC
    ''', [batasTerlambat]);

    final byPeriode = <String, StatistikBulananTugas>{};
    for (final row in hasil) {
      final periode = row['periode'] as String?;
      if (periode == null || periode.length < 7) continue;
      final parts = periode.split('-');
      if (parts.length != 2) continue;
      final tahun = int.tryParse(parts[0]);
      final bulan = int.tryParse(parts[1]);
      if (tahun == null || bulan == null) continue;

      byPeriode[periode] = StatistikBulananTugas(
        tahun: tahun,
        bulan: bulan,
        periode: periode,
        total: (row['total'] as num?)?.toInt() ?? 0,
        selesai: (row['selesai'] as num?)?.toInt() ?? 0,
        belumSelesai: (row['belum_selesai'] as num?)?.toInt() ?? 0,
        terlambat: (row['terlambat'] as num?)?.toInt() ?? 0,
      );
    }

    if (!isiBulanKosong) {
      return byPeriode.values.toList();
    }

    final daftar = <StatistikBulananTugas>[];
    for (var i = jumlahBulan - 1; i >= 0; i--) {
      final tgl = DateTime(jangkar.year, jangkar.month - i, 1);
      final key =
          '${tgl.year.toString().padLeft(4, '0')}-${tgl.month.toString().padLeft(2, '0')}';
      daftar.add(
        byPeriode[key] ??
            StatistikBulananTugas(
              tahun: tgl.year,
              bulan: tgl.month,
              periode: key,
            ),
      );
    }
    return daftar;
  }

  /// Query ringkasan jumlah tugas dan persentase penyelesaian per mata kuliah.
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) {
    return MataKuliahRepository(appDatabase: _appDatabase)
        .getRingkasanMataKuliah(sekarang: sekarang);
  }

  /// Query daftar tugas yang mendekati tenggat (dan opsional yang sudah terlewat).
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async {
    final db = await _db;
    final now = sekarang ?? DateTime.now();
    final conditions = <String>['t.status = 0'];
    final args = <Object?>[];

    if (!sertakanTerlambat) {
      conditions.add('t.tenggat >= ?');
      args.add(now.toIso8601String());
    }

    if (rentang != null) {
      conditions.add('t.tenggat <= ?');
      args.add(now.add(rentang).toIso8601String());
    }

    final whereClause = 'WHERE ${conditions.join(' AND ')}';
    args.add(limit);

    final hasil = await db.rawQuery('''
      SELECT
        t.*,
        mk.nama_mata_kuliah,
        mk.kode_mata_kuliah
      FROM tugas t
      INNER JOIN mata_kuliah mk ON t.mata_kuliah_id = mk.id
      $whereClause
      ORDER BY t.tenggat ASC
      LIMIT ?
    ''', args);

    return hasil.map((data) => Tugas.fromMap(data)).toList();
  }

  /// Mengambil data tugas terkelompok untuk halaman Notifikasi Pengingat.
  Future<DataNotifikasiPengingat> getDataNotifikasiPengingat({
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    final pengaturanRepo =
        PengaturanPengingatRepository(appDatabase: _appDatabase);
    final pengaturan = await pengaturanRepo.getPengaturan();
    final semuaTugas = await getAllTugas();

    final terlewatiTenggat = <Tugas>[];
    final mendekatiTenggat = <Tugas>[];
    final terjadwal = <Tugas>[];
    final selesai = <Tugas>[];

    for (final tugas in semuaTugas) {
      switch (tugas.kategoriPengingat(
        jamSebelum: pengaturan.jamSebelum,
        sekarang: now,
      )) {
        case KategoriPengingatTugas.terlewatiTenggat:
          terlewatiTenggat.add(tugas);
        case KategoriPengingatTugas.pengingatH1:
          mendekatiTenggat.add(tugas);
        case KategoriPengingatTugas.terjadwal:
          terjadwal.add(tugas);
        case KategoriPengingatTugas.selesai:
          selesai.add(tugas);
      }
    }

    return DataNotifikasiPengingat(
      pengaturan: pengaturan,
      terlewatiTenggat: terlewatiTenggat,
      mendekatiTenggat: mendekatiTenggat,
      terjadwal: terjadwal,
      selesai: selesai,
    );
  }

  /// Mengaktifkan/menonaktifkan pengingat lokal H-1 pada satu tugas.
  Future<int> setPengingatTugas(int id, bool aktif) async {
    final db = await _db;
    return await db.update(
      'tugas',
      {'pengingat_aktif': aktif ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menandai notifikasi satu tugas sebagai sudah dibaca.
  Future<int> tandaiNotifikasiDibaca(int id) async {
    final db = await _db;
    return await db.update(
      'tugas',
      {'notifikasi_dibaca': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menandai seluruh tugas terlambat atau mendekati tenggat sebagai sudah dibaca.
  Future<int> tandaiSemuaNotifikasiDibaca({DateTime? sekarang}) async {
    final db = await _db;
    final now = sekarang ?? DateTime.now();
    final pengaturan =
        await PengaturanPengingatRepository(appDatabase: _appDatabase)
            .getPengaturan();
    final batasPengingat =
        now.add(Duration(hours: pengaturan.jamSebelum)).toIso8601String();

    return await db.update(
      'tugas',
      {'notifikasi_dibaca': 1},
      where: 'status = 0 AND notifikasi_dibaca = 0 AND tenggat <= ?',
      whereArgs: [batasPengingat],
    );
  }

  /// Menghitung jumlah notifikasi (terlewati & mendekati tenggat) yang belum dibaca.
  Future<int> countNotifikasiBelumDibaca({DateTime? sekarang}) async {
    final db = await _db;
    final now = sekarang ?? DateTime.now();
    final pengaturan =
        await PengaturanPengingatRepository(appDatabase: _appDatabase)
            .getPengaturan();
    final batasPengingat =
        now.add(Duration(hours: pengaturan.jamSebelum)).toIso8601String();

    final hasil = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM tugas
      WHERE status = 0
        AND notifikasi_dibaca = 0
        AND tenggat <= ?
      ''',
      [batasPengingat],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }
}
