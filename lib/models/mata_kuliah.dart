
class MataKuliah {
  final int? id;
  final String kodeMataKuliah;
  final String namaMataKuliah;
  final String namaDosen;
  final int sks;
  final String semester;

  const MataKuliah({
    this.id,
    required this.kodeMataKuliah,
    required this.namaMataKuliah,
    required this.namaDosen,
    this.sks = 3,
    this.semester = '',
  });

  // Mengubah objek menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_mata_kuliah': kodeMataKuliah,
      'nama_mata_kuliah': namaMataKuliah,
      'nama_dosen': namaDosen,
      'sks': sks,
      'semester': semester,
    };
  }

  // Mengubah data SQLite menjadi objek.
  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: (map['id'] as num?)?.toInt(),
      kodeMataKuliah: (map['kode_mata_kuliah'] as String?) ?? '',
      namaMataKuliah: (map['nama_mata_kuliah'] as String?) ?? '',
      namaDosen: (map['nama_dosen'] as String?) ?? '',
      sks: (map['sks'] as num?)?.toInt() ?? 3,
      semester: (map['semester'] as String?) ?? '',
    );
  }

  MataKuliah copyWith({
    int? id,
    String? kodeMataKuliah,
    String? namaMataKuliah,
    String? namaDosen,
    int? sks,
    String? semester,
  }) {
    return MataKuliah(
      id: id ?? this.id,
      kodeMataKuliah: kodeMataKuliah ?? this.kodeMataKuliah,
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      namaDosen: namaDosen ?? this.namaDosen,
      sks: sks ?? this.sks,
      semester: semester ?? this.semester,
    );
  }
}
