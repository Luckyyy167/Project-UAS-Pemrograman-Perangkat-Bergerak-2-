import 'package:flutter/foundation.dart';

import '../models/tugas.dart';
import '../repositories/tugas_repository.dart';

enum FilterStatusTugas { semua, belumSelesai, selesai, terlambat }

class TugasViewModel extends ChangeNotifier {
  final TugasRepository _repository;

  TugasViewModel({TugasRepository? repository})
      : _repository = repository ?? TugasRepository();

  List<Tugas> _daftarTugas = [];
  TugasRingkasan _ringkasan = const TugasRingkasan();
  bool _isLoading = false;
  String? _errorMessage;
  String _keyword = '';
  int? _selectedMataKuliahId;
  FilterStatusTugas _filterStatus = FilterStatusTugas.semua;

  List<Tugas> get daftarTugas => List.unmodifiable(_daftarTugas);
  TugasRingkasan get ringkasan => _ringkasan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get keyword => _keyword;
  int? get selectedMataKuliahId => _selectedMataKuliahId;
  FilterStatusTugas get filterStatus => _filterStatus;

  Future<void> loadTugas() async {
    await _jalankanAksi(() async {
      await _muatData();
    });
  }

  /// Memperbarui daftar dan ringkasan tanpa menampilkan indikator loading.
  Future<void> refreshSilently() async {
    try {
      await _muatData();
      _errorMessage = null;
      notifyListeners();
    } catch (_) {
      // Abaikan kegagalan sinkronisasi latar belakang agar UI tetap stabil.
    }
  }

  Future<void> setSearchKeyword(String keyword) async {
    _keyword = keyword;
    await loadTugas();
  }

  Future<void> setFilter({
    int? mataKuliahId,
    bool ubahMataKuliah = false,
    FilterStatusTugas? status,
  }) async {
    if (ubahMataKuliah) {
      _selectedMataKuliahId = mataKuliahId;
    }
    if (status != null) {
      _filterStatus = status;
    }
    await loadTugas();
  }

  Future<void> resetFilter() async {
    _keyword = '';
    _selectedMataKuliahId = null;
    _filterStatus = FilterStatusTugas.semua;
    await loadTugas();
  }

  Future<bool> tambahTugas(Tugas tugas) async {
    final valid = _validasiTugas(tugas);
    if (!valid) return false;

    return _jalankanAksi(() async {
      await _repository.tambahTugas(
        tugas.copyWith(judulTugas: tugas.judulTugas.trim()),
      );
      await _muatData();
    });
  }

  Future<bool> ubahTugas(Tugas tugas) async {
    final valid = _validasiTugas(tugas);
    if (!valid) return false;

    return _jalankanAksi(() async {
      await _repository.ubahTugas(
        tugas.copyWith(judulTugas: tugas.judulTugas.trim()),
      );
      await _muatData();
    });
  }

  Future<bool> toggleStatusTugas(Tugas tugas) async {
    if (tugas.id == null) {
      _errorMessage = 'ID tugas tidak ditemukan';
      notifyListeners();
      return false;
    }

    return _jalankanAksi(() async {
      await _repository.ubahStatusTugas(tugas.id!, !tugas.selesai);
      await _muatData();
    });
  }

  Future<bool> hapusTugas(int id) async {
    return _jalankanAksi(() async {
      await _repository.hapusTugas(id);
      await _muatData();
    });
  }

  bool _validasiTugas(Tugas tugas) {
    if (tugas.judulTugas.trim().isEmpty) {
      _errorMessage = 'Judul tugas tidak boleh kosong';
      notifyListeners();
      return false;
    }
    if (tugas.mataKuliahId <= 0) {
      _errorMessage = 'Mata kuliah harus dipilih';
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> _muatData() async {
    final bool? selesaiFilter = switch (_filterStatus) {
      FilterStatusTugas.semua => null,
      FilterStatusTugas.belumSelesai => false,
      FilterStatusTugas.selesai => true,
      FilterStatusTugas.terlambat => null,
    };

    _daftarTugas = await _repository.cariDanFilterTugas(
      keyword: _keyword,
      mataKuliahId: _selectedMataKuliahId,
      selesai: selesaiFilter,
      hanyaTerlambat: _filterStatus == FilterStatusTugas.terlambat,
    );
    _ringkasan = await _repository.getRingkasanTugas();
  }

  Future<bool> _jalankanAksi(Future<void> Function() aksi) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await aksi();
      return true;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memproses data tugas';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
