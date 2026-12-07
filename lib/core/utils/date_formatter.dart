import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  // Format tanggal ringkas untuk daftar tugas.
  static String formatTanggal(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}
