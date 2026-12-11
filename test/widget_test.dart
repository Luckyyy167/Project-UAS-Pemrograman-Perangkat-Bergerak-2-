import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas_kelompok_2/main.dart';

void main() {
  test('Format tanggal tugas', () {
    expect(formatDate(DateTime(2026, 12, 9)), '9 Des 2026');
  });
}
