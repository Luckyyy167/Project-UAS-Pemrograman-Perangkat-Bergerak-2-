
import 'package:flutter/foundation.dart';

import '../models/mata_kuliah.dart';
import '../repositories/mata_kuliah_repository.dart';

class MataKuliahViewModel extends ChangeNotifier {
  final MataKuliahRepository _repository;

  MataKuliahViewModel({
    MataKuliahRepository? repository,
  }) : _repository = repository ?? MataKuliahRepository();

  List<MataKuliah> _mataKuliah = [];
  bool _isLoading = false;
  String? _error;

  List<MataKuliah> get mataKuliah => _mataKuliah;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMataKuliah() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _mataKuliah = await _repository.getAllMataKuliah();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> tambahMataKuliah(MataKuliah data) async {
    try {
      await _repository.tambahMataKuliah(data);
      await loadMataKuliah();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> ubahMataKuliah(MataKuliah data) async {
    try {
      await _repository.ubahMataKuliah(data);
      await loadMataKuliah();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusMataKuliah(int id) async {
    try {
      await _repository.hapusMataKuliah(id);
      await loadMataKuliah();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
