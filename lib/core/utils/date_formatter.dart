import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  // Format tanggal ringkas untuk daftar tugas.
  static String formatTanggal(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Format tanggal lengkap beserta jam tenggat.
  static String formatTanggalWaktu(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  // Label singkat status tenggat untuk ditampilkan di kartu tugas.
  static String formatLabelTenggat(
    DateTime tenggat, {
    bool selesai = false,
    DateTime? sekarang,
  }) {
    if (selesai) {
      return 'Selesai';
    }

    final now = sekarang ?? DateTime.now();
    if (tenggat.isBefore(now)) {
      return 'Terlambat';
    }

    final hariIni = DateTime.utc(now.year, now.month, now.day);
    final hariTenggat = DateTime.utc(tenggat.year, tenggat.month, tenggat.day);
    final selisihHari = hariTenggat.difference(hariIni).inDays;

    if (selisihHari == 0) {
      return 'Hari ini';
    }
    if (selisihHari == 1) {
      return 'Besok';
    }

    return formatTanggal(tenggat);
  }
}
