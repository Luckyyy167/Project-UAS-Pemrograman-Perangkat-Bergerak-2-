/// Validator terpusat untuk form identitas profil mahasiswa Taskora.
class ProfilMahasiswaValidator {
  ProfilMahasiswaValidator._();

  static final RegExp _nimDigitRegex = RegExp(r'^\d+$');

  static String? validateNama(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama mahasiswa tidak boleh kosong.';
    }
    if (trimmed.length < 2) {
      return 'Nama mahasiswa minimal 2 karakter.';
    }
    return null;
  }

  static String? validateNim(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'NIM wajib diisi.';
    }
    if (!_nimDigitRegex.hasMatch(trimmed)) {
      return 'NIM hanya boleh berisi angka.';
    }
    if (trimmed.length < 5 || trimmed.length > 20) {
      return 'NIM harus terdiri dari 5 sampai 20 digit.';
    }
    return null;
  }

  static String? validateNamaKampus(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama kampus wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Nama kampus minimal 3 karakter.';
    }
    return null;
  }
}
