
import 'package:flutter/foundation.dart';

import '../models/statistik_tugas.dart';
import '../models/tugas.dart';
import '../repositories/tugas_repository.dart';

enum FilterStatusTugas {
  semua,
  belumSelesai,
  selesai,
  terlambat,
}

class TugasViewModel extends ChangeNotifier {
  final TugasRepository _repository;

  TugasViewModel({
    TugasRepository? repository,
  }) : _repository = repository ?? TugasRepository();

  List<Tugas> _daftarTugas = [];
  List<Tugas> _tugasMendekatiTenggat = [];
  List<StatistikBulananTugas> _statistikBulanan = [];
  List<RingkasanMataKuliah> _ringkasanPerMataKuliah = [];
  TugasRingkasan _ringkasan = const TugasRingkasan();

  bool _isLoading = false;
  String? _errorMessage;

  String _keyword = '';
  int? _selectedMataKuliahId;
  FilterStatusTugas _filterStatus = FilterStatusTugas.semua;
  UrutanTugas _urutan = UrutanTugas.tenggatTerdekat;
  bool _kecualikanTerlambatPadaBelumSelesai = false;

  // Getter untuk kompatibilitas kedua versi aplikasi.
  List<Tugas> get tugas => List.unmodifiable(_daftarTugas);
  List<Tugas> get daftarTugas => List.unmodifiable(_daftarTugas);
  List<Tugas> get tugasMendekatiTenggat =>
      List.unmodifiable(_tugasMendekatiTenggat);
  List<StatistikBulananTugas> get statistikBulanan =>
      List.unmodifiable(_statistikBulanan);
  List<RingkasanMataKuliah> get ringkasanPerMataKuliah =>
      List.unmodifiable(_ringkasanPerMataKuliah);

  TugasRingkasan get ringkasan => _ringkasan;

  bool get isLoading => _isLoading;

  String? get error => _errorMessage;
  String? get errorMessage => _errorMessage;

  String get keyword => _keyword;

  int? get selectedMataKuliahId => _selectedMataKuliahId;

  FilterStatusTugas get filterStatus => _filterStatus;

  UrutanTugas get urutan => _urutan;

  bool get kecualikanTerlambatPadaBelumSelesai =>
      _kecualikanTerlambatPadaBelumSelesai;

  // READ
  Future<Tugas?> getTugasById(int id) {
    return _repository.getTugasById(id);
  }

  Future<void> loadTugas() async {
    await _jalankanAksi(() async {
      await _muatData();
    });
  }

  Future<void> refreshSilently() async {
    try {
      await _muatData();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // SEARCH
  Future<void> setSearchKeyword(String keyword) async {
    _keyword = keyword;
    await loadTugas();
  }

  // SORT
  Future<void> setUrutan(UrutanTugas urutan) async {
    _urutan = urutan;
    await loadTugas();
  }

  // FILTER
  Future<void> setFilter({
    int? mataKuliahId,
    bool ubahMataKuliah = false,
    FilterStatusTugas? status,
    UrutanTugas? urutan,
    bool? kecualikanTerlambatPadaBelumSelesai,
  }) async {
    if (ubahMataKuliah) {
      _selectedMataKuliahId = mataKuliahId;
    }

    if (status != null) {
      _filterStatus = status;
    }

    if (urutan != null) {
      _urutan = urutan;
    }

    if (kecualikanTerlambatPadaBelumSelesai != null) {
      _kecualikanTerlambatPadaBelumSelesai =
          kecualikanTerlambatPadaBelumSelesai;
    }

    await loadTugas();
  }

  Future<void> resetFilter() async {
    _keyword = '';
    _selectedMataKuliahId = null;
    _filterStatus = FilterStatusTugas.semua;
    _urutan = UrutanTugas.tenggatTerdekat;

    await loadTugas();
  }

  // CREATE
  Future<bool> tambahTugas(Tugas tugasBaru) async {
    if (!_validasiTugas(tugasBaru)) return false;

    return _jalankanAksi(() async {
      await _repository.tambahTugas(
        tugasBaru.copyWith(
          judulTugas: tugasBaru.judulTugas.trim(),
        ),
      );

      await _muatData();
    });
  }

  // UPDATE
  Future<bool> ubahTugas(Tugas tugas) async {
    if (!_validasiTugas(tugas)) return false;

    return _jalankanAksi(() async {
      await _repository.ubahTugas(
        tugas.copyWith(
          judulTugas: tugas.judulTugas.trim(),
        ),
      );

      await _muatData();
    });
  }

  // UPDATE STATUS - API versi CLASSROOM
  Future<bool> ubahStatusTugas(int id, bool selesai) async {
    return _jalankanAksi(() async {
      await _repository.ubahStatusTugas(id, selesai);
      await _muatData();
    });
  }

  // UPDATE STATUS - API versi sebelumnya
  Future<bool> toggleStatusTugas(Tugas tugas) async {
    if (tugas.id == null) {
      _errorMessage = 'ID tugas tidak ditemukan.';
      notifyListeners();
      return false;
    }

    return ubahStatusTugas(tugas.id!, !tugas.selesai);
  }

  // UPDATE PENGINGAT TUGAS
  Future<bool> setPengingatTugas(int id, bool aktif) async {
    return _jalankanAksi(() async {
      await _repository.setPengingatTugas(id, aktif);
      await _muatData();
    });
  }

  // DELETE
  Future<bool> hapusTugas(int id) async {
    return _jalankanAksi(() async {
      await _repository.hapusTugas(id);
      await _muatData();
    });
  }

  // VALIDATION
  bool _validasiTugas(Tugas tugas) {
    if (tugas.judulTugas.trim().isEmpty) {
      _errorMessage = 'Judul tugas tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    if (tugas.mataKuliahId <= 0) {
      _errorMessage = 'Mata kuliah harus dipilih.';
      notifyListeners();
      return false;
    }

    return true;
  }

  // LOAD DATA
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
      kecualikanTerlambat: _kecualikanTerlambatPadaBelumSelesai,
      urutan: _urutan,
    );

    _ringkasan = await _repository.getRingkasanTugas();
    _tugasMendekatiTenggat = await _repository.getTugasMendekatiTenggat();
    _statistikBulanan = await _repository.getStatistikBulanan();
    _ringkasanPerMataKuliah = await _repository.getRingkasanPerMataKuliah();
  }

  // ACTION HANDLER
  Future<bool> _jalankanAksi(
    Future<void> Function() aksi,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await aksi();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
