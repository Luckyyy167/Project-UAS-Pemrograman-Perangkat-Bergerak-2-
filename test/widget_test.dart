import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas_kelompok_2/main.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';

class _TestTugasRepository extends TugasRepository {
  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    DateTime? sekarang,
  }) async {
    return [];
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    return const TugasRingkasan();
  }
}

void main() {
  testWidgets('Menampilkan dashboard Liquid Glass dan membuka dialog tambah tugas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        tugasRepository: _TestTugasRepository(),
        daftarMataKuliah: const [
          MataKuliah(
            id: 1,
            kodeMataKuliah: 'IF101',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengelola Tugas Kuliah'), findsOneWidget);
    expect(find.text('Belum ada tugas kuliah yang tercatat.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Tugas Kuliah'), findsOneWidget);
  });
}
