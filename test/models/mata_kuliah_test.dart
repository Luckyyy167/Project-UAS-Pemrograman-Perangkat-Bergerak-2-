import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';

void main() {
  test('toMap dan fromMap MataKuliah mencakup sks dan semester', () {
    const mk = MataKuliah(
      id: 2,
      kodeMataKuliah: 'TIF312',
      namaMataKuliah: 'Pemrograman Web Lanjut',
      namaDosen: 'Budi Santoso, S.Kom., M.T.',
      sks: 3,
      semester: 'Semester 5 — Ganjil 2026',
    );

    final map = mk.toMap();
    expect(map['id'], 2);
    expect(map['kode_mata_kuliah'], 'TIF312');
    expect(map['nama_mata_kuliah'], 'Pemrograman Web Lanjut');
    expect(map['nama_dosen'], 'Budi Santoso, S.Kom., M.T.');
    expect(map['sks'], 3);
    expect(map['semester'], 'Semester 5 — Ganjil 2026');

    final hasil = MataKuliah.fromMap(map);
    expect(hasil.id, 2);
    expect(hasil.kodeMataKuliah, 'TIF312');
    expect(hasil.namaMataKuliah, 'Pemrograman Web Lanjut');
    expect(hasil.namaDosen, 'Budi Santoso, S.Kom., M.T.');
    expect(hasil.sks, 3);
    expect(hasil.semester, 'Semester 5 — Ganjil 2026');
  });

  test('fromMap menggunakan nilai default untuk data lama tanpa sks/semester', () {
    final hasil = MataKuliah.fromMap({
      'id': 1,
      'kode_mata_kuliah': 'TRPL201',
      'nama_mata_kuliah': 'Pemrograman Mobile',
      'nama_dosen': 'Dosen Pemrograman Mobile',
    });

    expect(hasil.sks, 3);
    expect(hasil.semester, '');
  });

  test('copyWith mempertahankan nilai lama saat sebagian field diubah', () {
    const awal = MataKuliah(
      id: 4,
      kodeMataKuliah: 'TIF202',
      namaMataKuliah: 'Basis Data',
      namaDosen: 'Pak Andi',
      sks: 3,
      semester: 'Ganjil 2026',
    );

    final diubah = awal.copyWith(sks: 4, semester: 'Semester 3 — Ganjil 2026');
    expect(diubah.id, 4);
    expect(diubah.kodeMataKuliah, 'TIF202');
    expect(diubah.sks, 4);
    expect(diubah.semester, 'Semester 3 — Ganjil 2026');
  });
}
