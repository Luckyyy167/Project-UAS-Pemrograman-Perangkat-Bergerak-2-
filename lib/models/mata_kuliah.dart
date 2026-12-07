
class MataKuliah {
  final int? id;
  final String kodeMataKuliah;
  final String namaMataKuliah;
  final String namaDosen;

  const MataKuliah({
    this.id,
    required this.kodeMataKuliah,
    required this.namaMataKuliah,
    required this.namaDosen,
  });

  // Mengubah objek menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_mata_kuliah': kodeMataKuliah,
      'nama_mata_kuliah': namaMataKuliah,
      'nama_dosen': namaDosen,
    };
  }

  // Mengubah data SQLite menjadi objek.
  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'] as int?,
      kodeMataKuliah: map['kode_mata_kuliah'] as String,
      namaMataKuliah: map['nama_mata_kuliah'] as String,
      namaDosen: map['nama_dosen'] as String,
    );
  }
}
