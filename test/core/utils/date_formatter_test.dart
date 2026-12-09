import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/utils/date_formatter.dart';

void main() {
  test(
    'formatTanggal dan formatTanggalWaktu memformat tanggal dengan benar',
    () {
      final tanggal = DateTime(2026, 12, 7, 22, 30);

      expect(DateFormatter.formatTanggal(tanggal), '07 Dec 2026');
      expect(DateFormatter.formatTanggalWaktu(tanggal), '07 Dec 2026, 22:30');
    },
  );

  test(
    'formatLabelTenggat menampilkan Selesai atau Terlambat sesuai kondisi',
    () {
      final sekarang = DateTime(2026, 12, 7, 14, 0);
      final lewat = DateTime(2026, 12, 7, 13, 0);

      expect(
        DateFormatter.formatLabelTenggat(
          lewat,
          selesai: true,
          sekarang: sekarang,
        ),
        'Selesai',
      );
      expect(
        DateFormatter.formatLabelTenggat(
          lewat,
          selesai: false,
          sekarang: sekarang,
        ),
        'Terlambat',
      );
    },
  );

  test('formatLabelTenggat menampilkan Hari ini, Besok, atau tanggal', () {
    final sekarang = DateTime(2026, 12, 7, 10, 0);

    expect(
      DateFormatter.formatLabelTenggat(
        DateTime(2026, 12, 7, 23, 59),
        sekarang: sekarang,
      ),
      'Hari ini',
    );
    expect(
      DateFormatter.formatLabelTenggat(
        DateTime(2026, 12, 8, 9, 0),
        sekarang: sekarang,
      ),
      'Besok',
    );
    expect(
      DateFormatter.formatLabelTenggat(
        DateTime(2026, 12, 12, 9, 0),
        sekarang: sekarang,
      ),
      '12 Dec 2026',
    );
  });
}
