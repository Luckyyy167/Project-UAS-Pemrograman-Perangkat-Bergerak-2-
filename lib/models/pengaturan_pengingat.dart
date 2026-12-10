class PengaturanPengingat {
  final int id;
  final bool pengingatAktif;
  final int jamSebelum;
  final DateTime? diperbaruiPada;

  const PengaturanPengingat({
    this.id = 1,
    this.pengingatAktif = true,
    this.jamSebelum = 24,
    this.diperbaruiPada,
  });

  /// Mengubah objek menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap({DateTime? waktuSekarang}) {
    final now = waktuSekarang ?? DateTime.now();
    return {
      'id': id,
      'pengingat_aktif': pengingatAktif ? 1 : 0,
      'jam_sebelum': jamSebelum,
      'diperbarui_pada': (diperbaruiPada ?? now).toIso8601String(),
    };
  }

  /// Membentuk objek [PengaturanPengingat] dari baris SQLite.
  factory PengaturanPengingat.fromMap(Map<String, dynamic> map) {
    return PengaturanPengingat(
      id: (map['id'] as num?)?.toInt() ?? 1,
      pengingatAktif: map['pengingat_aktif'] == null
          ? true
          : (map['pengingat_aktif'] as num).toInt() == 1,
      jamSebelum: (map['jam_sebelum'] as num?)?.toInt() ?? 24,
      diperbaruiPada: map['diperbarui_pada'] is String
          ? DateTime.tryParse(map['diperbarui_pada'] as String)
          : null,
    );
  }

  PengaturanPengingat copyWith({
    int? id,
    bool? pengingatAktif,
    int? jamSebelum,
    DateTime? diperbaruiPada,
  }) {
    return PengaturanPengingat(
      id: id ?? this.id,
      pengingatAktif: pengingatAktif ?? this.pengingatAktif,
      jamSebelum: jamSebelum ?? this.jamSebelum,
      diperbaruiPada: diperbaruiPada ?? this.diperbaruiPada,
    );
  }
}
