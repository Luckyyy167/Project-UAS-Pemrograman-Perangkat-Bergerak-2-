import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';

void main() {
  test('toMap tidak menyertakan kolom hasil join mata kuliah', () {
    final tugas = Tugas(
      id: 1,
      mataKuliahId: 2,
      judulTugas: 'Laporan Praktikum',
      deskripsi: 'Buat ERD dan normalisasi',
      tenggat: DateTime(2026, 12, 20, 23, 59),
      selesai: false,
      namaMataKuliah: 'Basis Data',
      kodeMataKuliah: 'IF101',
    );

    final map = tugas.toMap();

    expect(map['id'], 1);
    expect(map['mata_kuliah_id'], 2);
    expect(map['judul_tugas'], 'Laporan Praktikum');
    expect(map['status'], 0);
    expect(map.containsKey('nama_mata_kuliah'), false);
    expect(map.containsKey('kode_mata_kuliah'), false);
  });
}
