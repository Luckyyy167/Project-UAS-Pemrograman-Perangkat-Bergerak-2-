import 'package:flutter/foundation.dart';

import '../core/services/notifikasi_service.dart';
import '../models/pengaturan_pengingat.dart';
import '../repositories/pengaturan_pengingat_repository.dart';
import '../repositories/tugas_repository.dart';

class PengingatViewModel extends ChangeNotifier {
  final PengaturanPengingatRepository _pengaturanRepository;
  final TugasRepository _tugasRepository;
  final NotifikasiService? _notifikasiService;

  PengingatViewModel({
    PengaturanPengingatRepository? pengaturanRepository,
    TugasRepository? tugasRepository,
    this._notifikasiService,
  }) : _pengaturanRepository =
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
      await _sinkronkanSemuaNotifikasi();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _sinkronkanSemuaNotifikasi() async {
    final service = _notifikasiService;
    if (service == null) return;

    final pengaturan = await _pengaturanRepository.getPengaturan();
    final semuaTugas = await _tugasRepository.getAllTugas();

    for (final tugas in semuaTugas) {
      final id = tugas.id;
      if (id == null) continue;

      await service.batalkanNotifikasiTugas(id);

      if (!pengaturan.pengingatAktif ||
          !tugas.pengingatAktif ||
          tugas.selesai) {
        continue;
      }

      final namaMatkul = tugas.namaMataKuliah ?? 'Tugas kuliah';

      await service.jadwalkanNotifikasi(
        id: id * 10 + 1,
        judul: 'Pengingat tugas',
        isi: '$namaMatkul: ${tugas.judulTugas} akan segera tenggat.',
        waktu: tugas.tenggat.subtract(Duration(hours: pengaturan.jamSebelum)),
      );

      await service.jadwalkanNotifikasi(
        id: id * 10 + 2,
        judul: 'Tenggat tugas',
        isi: '${tugas.judulTugas} sudah mencapai tenggat.',
        waktu: tugas.tenggat,
      );

      await service.jadwalkanNotifikasi(
        id: id * 10 + 3,
        judul: 'Tugas terlambat',
        isi: '${tugas.judulTugas} belum diselesaikan.',
        waktu: tugas.tenggat.add(const Duration(minutes: 1)),
      );
    }
  }

  Future<bool> setPengingatOtomatisAktif(bool aktif) async {
    try {
      if (aktif && _notifikasiService != null) {
        final izin = await _notifikasiService.mintaIzinNotifikasi();

        if (izin == false) {
          _error = 'Izin notifikasi belum diberikan.';
          notifyListeners();
          return false;
        }
      }

      await _pengaturanRepository.setPengingatOtomatisAktif(aktif);
      await _sinkronkanSemuaNotifikasi();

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
