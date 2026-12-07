
class Tugas {
  final int? id;
  final int mataKuliahId;
  final String judulTugas;
  final String deskripsi;
  final DateTime tenggat;
  final bool selesai;
  final String? namaMataKuliah;
  final String? kodeMataKuliah;

  const Tugas({
    this.id,
    required this.mataKuliahId,
    required this.judulTugas,
    required this.deskripsi,
    required this.tenggat,
    this.selesai = false,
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
    };
  }

  // Mengubah data SQLite menjadi objek.
  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'] as int?,
      mataKuliahId: map['mata_kuliah_id'] as int,
      judulTugas: map['judul_tugas'] as String,
      deskripsi: map['deskripsi'] as String,
      tenggat: DateTime.parse(map['tenggat'] as String),
      selesai: (map['status'] as int) == 1,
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

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? judulTugas,
    String? deskripsi,
    DateTime? tenggat,
    bool? selesai,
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
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      kodeMataKuliah: kodeMataKuliah ?? this.kodeMataKuliah,
    );
  }
}
