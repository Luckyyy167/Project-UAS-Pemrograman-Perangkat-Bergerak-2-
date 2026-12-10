class Mahasiswa {
  final int? id;
  final String nama;
  final String nim;
  final String namaKampus;
  final DateTime? dibuatPada;
  final DateTime? diperbaruiPada;

  const Mahasiswa({
    this.id,
    required this.nama,
    required this.nim,
    required this.namaKampus,
    this.dibuatPada,
    this.diperbaruiPada,
  });

  /// Mengubah objek menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap({DateTime? waktuSekarang}) {
    final now = waktuSekarang ?? DateTime.now();
    return {
      'id': id,
      'nama': nama,
      'nim': nim,
      'nama_kampus': namaKampus,
      'dibuat_pada': (dibuatPada ?? now).toIso8601String(),
      'diperbarui_pada': (diperbaruiPada ?? now).toIso8601String(),
    };
  }

  /// Membentuk objek [Mahasiswa] dari baris hasil query SQLite.
  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      id: (map['id'] as num?)?.toInt(),
      nama: (map['nama'] as String?) ?? '',
      nim: (map['nim'] as String?) ?? '',
      namaKampus: (map['nama_kampus'] as String?) ?? '',
      dibuatPada: map['dibuat_pada'] is String
          ? DateTime.tryParse(map['dibuat_pada'] as String)
          : null,
      diperbaruiPada: map['diperbarui_pada'] is String
          ? DateTime.tryParse(map['diperbarui_pada'] as String)
          : null,
    );
  }

  /// Menghasilkan inisial maksimal 2 huruf dari nama mahasiswa.
  String get inisial {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return 'M';
    if (bagian.length == 1) {
      final kata = bagian.first;
      return (kata.length >= 2 ? kata.substring(0, 2) : kata).toUpperCase();
    }
    return '${bagian[0][0]}${bagian[1][0]}'.toUpperCase();
  }

  Mahasiswa copyWith({
    int? id,
    String? nama,
    String? nim,
    String? namaKampus,
    DateTime? dibuatPada,
    DateTime? diperbaruiPada,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nim: nim ?? this.nim,
      namaKampus: namaKampus ?? this.namaKampus,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diperbaruiPada: diperbaruiPada ?? this.diperbaruiPada,
    );
  }
}
