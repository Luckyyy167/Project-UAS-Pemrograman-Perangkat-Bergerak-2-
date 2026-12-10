
enum StatusTugas {
  belumSelesai,
  terlewat,
  selesai,
}

enum KategoriPengingatTugas {
  terlewatiTenggat,
  pengingatH1,
  terjadwal,
  selesai,
}

class Tugas {
  final int? id;
  final int mataKuliahId;
  final String judulTugas;
  final String deskripsi;
  final DateTime tenggat;
  final bool selesai;
  final DateTime? selesaiPada;
  final bool pengingatAktif;
  final bool notifikasiDibaca;
  final String? namaMataKuliah;
  final String? kodeMataKuliah;

  const Tugas({
    this.id,
    required this.mataKuliahId,
    required this.judulTugas,
    required this.deskripsi,
    required this.tenggat,
    this.selesai = false,
    this.selesaiPada,
    this.pengingatAktif = true,
    this.notifikasiDibaca = false,
    this.namaMataKuliah,
    this.kodeMataKuliah,
  });

  // Mengubah objek menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mata_kuliah_id': mataKuliahId,
      'judul_tugas': judulTugas,
      'deskripsi': deskripsi,
      'tenggat': tenggat.toIso8601String(),
      'status': selesai ? 1 : 0,
      'selesai_pada': selesaiPada?.toIso8601String(),
      'pengingat_aktif': pengingatAktif ? 1 : 0,
      'notifikasi_dibaca': notifikasiDibaca ? 1 : 0,
    };
  }

  // Mengubah data SQLite menjadi objek.
  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: (map['id'] as num?)?.toInt(),
      mataKuliahId: (map['mata_kuliah_id'] as num).toInt(),
      judulTugas: (map['judul_tugas'] as String?) ?? '',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      tenggat: DateTime.parse(map['tenggat'] as String),
      selesai: (map['status'] as num?)?.toInt() == 1,
      selesaiPada: map['selesai_pada'] is String
          ? DateTime.tryParse(map['selesai_pada'] as String)
          : null,
      pengingatAktif: map['pengingat_aktif'] == null
          ? true
          : (map['pengingat_aktif'] as num).toInt() == 1,
      notifikasiDibaca: map['notifikasi_dibaca'] == null
          ? false
          : (map['notifikasi_dibaca'] as num).toInt() == 1,
      namaMataKuliah: map['nama_mata_kuliah'] as String?,
      kodeMataKuliah: map['kode_mata_kuliah'] as String?,
    );
  }

  // Tugas dianggap terlambat jika belum selesai dan sudah melewati tenggat.
  bool isTerlambat([DateTime? sekarang]) {
    if (selesai) {
      return false;
    }
    return tenggat.isBefore(sekarang ?? DateTime.now());
  }

  bool get isOverdue => isTerlambat();

  /// Menghitung selisih waktu menuju tenggat (negatif jika sudah terlewat).
  Duration sisaWaktu([DateTime? sekarang]) {
    return tenggat.difference(sekarang ?? DateTime.now());
  }

  /// True jika belum selesai, belum terlewat, dan berada dalam jendela pengingat.
  bool isMendekatiTenggat({
    Duration batas = const Duration(hours: 24),
    DateTime? sekarang,
  }) {
    final now = sekarang ?? DateTime.now();
    if (selesai || isTerlambat(now)) {
      return false;
    }
    return tenggat.difference(now) <= batas;
  }

  /// Menghitung status tampilan secara dinamis dari penyelesaian dan tenggat.
  StatusTugas statusDinamis([DateTime? sekarang]) {
    if (selesai) {
      return StatusTugas.selesai;
    }
    if (isTerlambat(sekarang)) {
      return StatusTugas.terlewat;
    }
    return StatusTugas.belumSelesai;
  }

  /// Mengelompokkan tugas untuk kebutuhan halaman notifikasi pengingat.
  KategoriPengingatTugas kategoriPengingat({
    int jamSebelum = 24,
    DateTime? sekarang,
  }) {
    final now = sekarang ?? DateTime.now();
    if (selesai) {
      return KategoriPengingatTugas.selesai;
    }
    if (isTerlambat(now)) {
      return KategoriPengingatTugas.terlewatiTenggat;
    }
    if (isMendekatiTenggat(
      batas: Duration(hours: jamSebelum),
      sekarang: now,
    )) {
      return KategoriPengingatTugas.pengingatH1;
    }
    return KategoriPengingatTugas.terjadwal;
  }

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? judulTugas,
    String? deskripsi,
    DateTime? tenggat,
    bool? selesai,
    DateTime? selesaiPada,
    bool clearSelesaiPada = false,
    bool? pengingatAktif,
    bool? notifikasiDibaca,
    String? namaMataKuliah,
    String? kodeMataKuliah,
  }) {
    return Tugas(
      id: id ?? this.id,
      mataKuliahId: mataKuliahId ?? this.mataKuliahId,
      judulTugas: judulTugas ?? this.judulTugas,
      deskripsi: deskripsi ?? this.deskripsi,
      tenggat: tenggat ?? this.tenggat,
      selesai: selesai ?? this.selesai,
      selesaiPada: clearSelesaiPada ? null : (selesaiPada ?? this.selesaiPada),
      pengingatAktif: pengingatAktif ?? this.pengingatAktif,
      notifikasiDibaca: notifikasiDibaca ?? this.notifikasiDibaca,
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      kodeMataKuliah: kodeMataKuliah ?? this.kodeMataKuliah,
    );
  }
}
