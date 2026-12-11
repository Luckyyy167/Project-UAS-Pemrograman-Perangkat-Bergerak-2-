import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas_kelompok_2/main.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';

class _TestTugasRepository extends TugasRepository {
  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async {
    return [];
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    return const TugasRingkasan();
  }

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async {
    return const [];
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async {
    return const [];
  }

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async {
    return const [];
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
