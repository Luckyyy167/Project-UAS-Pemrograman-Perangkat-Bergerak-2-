import 'package:flutter/foundation.dart';

import '../models/pengaturan_pengingat.dart';
import '../repositories/pengaturan_pengingat_repository.dart';
import '../repositories/tugas_repository.dart';

class PengingatViewModel extends ChangeNotifier {
  final PengaturanPengingatRepository _pengaturanRepository;
  final TugasRepository _tugasRepository;

  PengingatViewModel({
    PengaturanPengingatRepository? pengaturanRepository,
    TugasRepository? tugasRepository,
  })  : _pengaturanRepository =
            pengaturanRepository ?? PengaturanPengingatRepository(),
        _tugasRepository = tugasRepository ?? TugasRepository();

  DataNotifikasiPengingat _data = const DataNotifikasiPengingat(
    pengaturan: PengaturanPengingat(),
  );
  bool _isLoading = false;
  String? _error;

  DataNotifikasiPengingat get data => _data;
  PengaturanPengingat get pengaturan => _data.pengaturan;
  int get jumlahBelumDibaca => _data.jumlahBelumDibaca;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPengingat() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _tugasRepository.getDataNotifikasiPengingat();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> setPengingatOtomatisAktif(bool aktif) async {
    try {
      await _pengaturanRepository.setPengingatOtomatisAktif(aktif);
      _data = await _tugasRepository.getDataNotifikasiPengingat();
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> tandaiSemuaDibaca() async {
    try {
      await _tugasRepository.tandaiSemuaNotifikasiDibaca();
      _data = await _tugasRepository.getDataNotifikasiPengingat();
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> tandaiDibaca(int tugasId) async {
    try {
      await _tugasRepository.tandaiNotifikasiDibaca(tugasId);
      _data = await _tugasRepository.getDataNotifikasiPengingat();
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
