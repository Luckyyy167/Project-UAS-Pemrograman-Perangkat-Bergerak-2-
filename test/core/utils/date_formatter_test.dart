import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/utils/date_formatter.dart';

void main() {
  test('formatTanggal dan formatTanggalWaktu memformat tanggal dengan benar', () {
    final tanggal = DateTime(2026, 12, 7, 22, 30);

    expect(DateFormatter.formatTanggal(tanggal), '07 Dec 2026');
    expect(DateFormatter.formatTanggalWaktu(tanggal), '07 Dec 2026, 22:30');
  });

  test('formatLabelTenggat menampilkan Selesai atau Terlambat sesuai kondisi', () {
    final sekarang = DateTime(2026, 12, 7, 14, 0);
    final lewat = DateTime(2026, 12, 7, 13, 0);

    expect(
      DateFormatter.formatLabelTenggat(lewat, selesai: true, sekarang: sekarang),
      'Selesai',
    );
    expect(
      DateFormatter.formatLabelTenggat(lewat, selesai: false, sekarang: sekarang),
      'Terlambat',
    );
  });
}
