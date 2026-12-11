import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/statistics/screens/ringkasan_statistik_screen.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';
import 'package:provider/provider.dart';

class _FakeStatTugasRepo extends TugasRepository {
  final List<Tugas> items;
  final List<StatistikBulananTugas> monthly;
  final List<RingkasanMataKuliah> perCourse;

  _FakeStatTugasRepo({
    this.items = const [],
    this.monthly = const [],
    this.perCourse = const [],
  });

  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async =>
      items;

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    final total = items.length;
    final selesai = items.where((t) => t.selesai).length;
    final terlambat = items.where((t) => t.isTerlambat(now)).length;
    return TugasRingkasan(
      total: total,
      selesai: selesai,
      belumSelesai: total - selesai,
      terlambat: terlambat,
      belumTerlambat: total - selesai - terlambat,
    );
  }

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async {
    return items.where((t) => !t.selesai).take(limit).toList();
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async =>
      monthly;

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async =>
      perCourse;
}

void main() {
  testWidgets(
    'RingkasanStatistikScreen menangani kondisi kosong tanpa pembagian nol',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final vm = TugasViewModel(repository: _FakeStatTugasRepo());

      await tester.pumpWidget(
        ChangeNotifierProvider<TugasViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const RingkasanStatistikScreen(showBottomNavigation: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0%'), findsWidgets);
      expect(find.text('0/0 tuntas'), findsOneWidget);
      expect(find.text('Belum ada mata kuliah yang tercatat.'), findsOneWidget);
      expect(find.text('Tidak ada tugas terlewat'), findsOneWidget);
    },
  );

  testWidgets(
    'RingkasanStatistikScreen menampilkan statistik, grafik bulanan, per matkul, dan alert tugas terlewat',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      const mkMobile = MataKuliah(
        id: 1,
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Mobile',
        namaDosen: 'Bu Sari',
      );
      final tasks = [
        Tugas(
          id: 10,
          mataKuliahId: 1,
          judulTugas: 'Proyek UAS SQLite',
          deskripsi: 'Terlewat',
          tenggat: now.subtract(const Duration(days: 2)),
          selesai: false,
          namaMataKuliah: 'Pemrograman Mobile',
          kodeMataKuliah: 'TIF304',
        ),
        // Tugas selesai yang tenggatnya sudah lewat tidak boleh dianggap terlewat.
        Tugas(
          id: 11,
          mataKuliahId: 1,
          judulTugas: 'Quiz Awal',
          deskripsi: 'Selesai',
          tenggat: now.subtract(const Duration(days: 4)),
          selesai: true,
          selesaiPada: now.subtract(const Duration(days: 5)),
          namaMataKuliah: 'Pemrograman Mobile',
          kodeMataKuliah: 'TIF304',
        ),
      ];

      final monthly = [
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 7,
          periode: '2026-07',
          total: 0,
          selesai: 0,
        ),
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 8,
          periode: '2026-08',
          total: 1,
          selesai: 1,
        ),
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 9,
          periode: '2026-09',
          total: 0,
          selesai: 0,
        ),
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 10,
          periode: '2026-10',
          total: 0,
          selesai: 0,
        ),
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 11,
          periode: '2026-11',
          total: 0,
          selesai: 0,
        ),
        const StatistikBulananTugas(
          tahun: 2026,
          bulan: 12,
          periode: '2026-12',
          total: 2,
          selesai: 1,
          belumSelesai: 1,
          terlambat: 1,
        ),
      ];

      final perCourse = [
        const RingkasanMataKuliah(
          mataKuliah: mkMobile,
          totalTugas: 2,
          selesai: 1,
          belumSelesai: 1,
          belumTerlambat: 0,
          terlambat: 1,
        ),
      ];

      Tugas? tappedOverdue;
      final vm = TugasViewModel(
        repository: _FakeStatTugasRepo(
          items: tasks,
          monthly: monthly,
          perCourse: perCourse,
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TugasViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: RingkasanStatistikScreen(
              onTaskTap: (t) => tappedOverdue = t,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('50%'), findsWidgets);
      expect(find.text('1/2 tuntas'), findsOneWidget);
      expect(find.text('Jul'), findsOneWidget);
      expect(find.text('Des'), findsOneWidget);
      expect(find.text('Pemrograman Mobile'), findsOneWidget);
      expect(find.text('2 tugas (50%)'), findsOneWidget);

      // Scroll ke Alert Tugas Terlewat dan pastikan hanya Proyek UAS SQLite yang muncul.
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('1 Tugas Terlewati Tenggat'), findsOneWidget);
      expect(find.text('Proyek UAS SQLite'), findsOneWidget);
      expect(find.text('Quiz Awal'), findsNothing);

      await tester.tap(find.text('Proyek UAS SQLite'));
      expect(tappedOverdue?.id, 10);
    },
  );
}
