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
}
