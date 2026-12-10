import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/pengaturan_pengingat.dart';

void main() {
  test('toMap dan fromMap PengaturanPengingat mengonversi boolean SQLite', () {
    final waktu = DateTime(2026, 12, 10, 12, 0);
    final pengaturan = PengaturanPengingat(
      id: 1,
      pengingatAktif: false,
      jamSebelum: 48,
      diperbaruiPada: waktu,
    );

    final map = pengaturan.toMap();
    expect(map['id'], 1);
    expect(map['pengingat_aktif'], 0);
    expect(map['jam_sebelum'], 48);
    expect(map['diperbarui_pada'], waktu.toIso8601String());

    final hasil = PengaturanPengingat.fromMap(map);
    expect(hasil.id, 1);
    expect(hasil.pengingatAktif, isFalse);
    expect(hasil.jamSebelum, 48);
    expect(hasil.diperbaruiPada, waktu);
  });
}
