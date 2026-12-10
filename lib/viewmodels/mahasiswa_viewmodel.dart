import 'package:flutter/foundation.dart';

import '../models/mahasiswa.dart';
import '../repositories/mahasiswa_repository.dart';

class MahasiswaViewModel extends ChangeNotifier {
  final MahasiswaRepository _repository;

  MahasiswaViewModel({
    MahasiswaRepository? repository,
  }) : _repository = repository ?? MahasiswaRepository();

  Mahasiswa? _profil;
  bool _sudahLogin = false;
  bool _isLoading = false;
  String? _error;

  Mahasiswa? get profil => _profil;
  bool get sudahLogin => _sudahLogin;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProfil() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profil = await _repository.getProfilMahasiswa();
      _sudahLogin = _profil != null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> simpanProfil(Mahasiswa mahasiswa) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.simpanProfilMahasiswa(mahasiswa);
      _profil = await _repository.getProfilMahasiswa();
      _sudahLogin = _profil != null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> ubahProfil(Mahasiswa mahasiswa) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.ubahProfilMahasiswa(mahasiswa);
      _profil = await _repository.getProfilMahasiswa();
      _sudahLogin = _profil != null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
