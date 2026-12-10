import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';

void main() {
  test('toMap dan fromMap Mahasiswa melakukan serialisasi dengan benar', () {
    final waktu = DateTime(2026, 12, 10, 9, 30);
    final mahasiswa = Mahasiswa(
      id: 1,
      nama: 'Lucky Dwi Darmawan',
      nim: '362558302010',
      namaKampus: 'Politeknik Negeri Banyuwangi',
      dibuatPada: waktu,
      diperbaruiPada: waktu,
    );

    final map = mahasiswa.toMap();
    expect(map['id'], 1);
    expect(map['nama'], 'Lucky Dwi Darmawan');
    expect(map['nim'], '362558302010');
    expect(map['nama_kampus'], 'Politeknik Negeri Banyuwangi');
    expect(map['dibuat_pada'], waktu.toIso8601String());
    expect(map['diperbarui_pada'], waktu.toIso8601String());

    final hasil = Mahasiswa.fromMap(map);
    expect(hasil.id, 1);
    expect(hasil.nama, 'Lucky Dwi Darmawan');
    expect(hasil.nim, '362558302010');
    expect(hasil.namaKampus, 'Politeknik Negeri Banyuwangi');
    expect(hasil.dibuatPada, waktu);
    expect(hasil.diperbaruiPada, waktu);
  });

  test('inisial menghasilkan huruf inisial yang sesuai', () {
    expect(
      const Mahasiswa(nama: 'Halo Mahasiswa', nim: '1', namaKampus: 'Poliwangi')
          .inisial,
      'HM',
    );
    expect(
      const Mahasiswa(nama: 'Mahasiswa', nim: '1', namaKampus: 'Poliwangi')
          .inisial,
      'MA',
    );
    expect(
      const Mahasiswa(nama: '  ', nim: '1', namaKampus: 'Poliwangi').inisial,
      'M',
    );
  });

  test('copyWith memperbarui field tertentu tanpa mengubah lainnya', () {
    const awal = Mahasiswa(
      id: 1,
      nama: 'Mahasiswa',
      nim: '362355401001',
      namaKampus: 'Politeknik Negeri Banyuwangi',
    );

    final diubah = awal.copyWith(nama: 'Andi Pratama');
    expect(diubah.id, 1);
    expect(diubah.nama, 'Andi Pratama');
    expect(diubah.nim, '362355401001');
    expect(diubah.namaKampus, 'Politeknik Negeri Banyuwangi');
  });
}
