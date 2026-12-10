import 'mata_kuliah.dart';

class StatistikBulananTugas {
  final int tahun;
  final int bulan;
  final String periode;
  final int total;
  final int selesai;
  final int belumSelesai;
  final int terlambat;

  const StatistikBulananTugas({
    required this.tahun,
    required this.bulan,
    required this.periode,
    this.total = 0,
    this.selesai = 0,
    this.belumSelesai = 0,
    this.terlambat = 0,
  });

  double get persentaseSelesai =>
      total == 0 ? 0.0 : (selesai / total) * 100;
}

class RingkasanMataKuliah {
  final MataKuliah mataKuliah;
  final int totalTugas;
  final int selesai;
  final int belumSelesai;
  final int belumTerlambat;
  final int terlambat;

  const RingkasanMataKuliah({
    required this.mataKuliah,
    this.totalTugas = 0,
    this.selesai = 0,
    this.belumSelesai = 0,
    this.belumTerlambat = 0,
    this.terlambat = 0,
  });

  double get persentaseSelesai =>
      totalTugas == 0 ? 0.0 : (selesai / totalTugas) * 100;
}
