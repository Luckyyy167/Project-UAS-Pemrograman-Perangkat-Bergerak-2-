import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/features/profile/validators/profil_mahasiswa_validator.dart';

void main() {
  test('validateNama menolak teks kosong dan terlalu pendek', () {
    expect(ProfilMahasiswaValidator.validateNama(''), isNotNull);
    expect(ProfilMahasiswaValidator.validateNama('   '), isNotNull);
    expect(ProfilMahasiswaValidator.validateNama('A'), isNotNull);
    expect(ProfilMahasiswaValidator.validateNama('Lucky Dwi'), isNull);
  });

  test('validateNim menolak kosong, non-angka, dan panjang di luar batas', () {
    expect(ProfilMahasiswaValidator.validateNim(''), isNotNull);
    expect(ProfilMahasiswaValidator.validateNim('abc12345'), isNotNull);
    expect(ProfilMahasiswaValidator.validateNim('1234'), isNotNull);
    expect(ProfilMahasiswaValidator.validateNim('362355401001'), isNull);
  });

  test('validateNamaKampus menolak teks kosong dan kurang dari 3 karakter', () {
    expect(ProfilMahasiswaValidator.validateNamaKampus(''), isNotNull);
    expect(ProfilMahasiswaValidator.validateNamaKampus('AB'), isNotNull);
    expect(
      ProfilMahasiswaValidator.validateNamaKampus('Politeknik Negeri Banyuwangi'),
      isNull,
    );
  });
}
