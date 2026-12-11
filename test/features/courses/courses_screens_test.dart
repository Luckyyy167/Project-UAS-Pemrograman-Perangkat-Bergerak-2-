import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/courses/screens/daftar_mata_kuliah_screen.dart';
import 'package:project_uas_kelompok_2/features/courses/screens/tambah_mata_kuliah_screen.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mata_kuliah_viewmodel.dart';
import 'package:provider/provider.dart';

class _FakeCourseRepo extends MataKuliahRepository {
  final List<MataKuliah> _courses;
  final Map<int, ({int total, int selesai, int terlambat})> _stats;
  int _nextId = 10;

  _FakeCourseRepo(
    List<MataKuliah> initial, {
    Map<int, ({int total, int selesai, int terlambat})>? stats,
  })  : _courses = List.of(initial),
        _stats = stats ?? {};

  @override
  Future<List<MataKuliah>> getAllMataKuliah() async => List.of(_courses);

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanMataKuliah({
    DateTime? sekarang,
  }) async {
    return _courses.map((mk) {
      final stat = _stats[mk.id];
      final total = stat?.total ?? 0;
      final selesai = stat?.selesai ?? 0;
      final terlambat = stat?.terlambat ?? 0;
      return RingkasanMataKuliah(
        mataKuliah: mk,
        totalTugas: total,
        selesai: selesai,
        belumSelesai: total - selesai,
        belumTerlambat: total - selesai - terlambat,
        terlambat: terlambat,
      );
    }).toList();
  }

  @override
  Future<int> tambahMataKuliah(MataKuliah mataKuliah) async {
    final baru = mataKuliah.copyWith(id: _nextId++);
    _courses.add(baru);
    return baru.id!;
  }

  @override
  Future<int> ubahMataKuliah(MataKuliah mataKuliah) async {
    final idx = _courses.indexWhere((c) => c.id == mataKuliah.id);
    if (idx != -1) _courses[idx] = mataKuliah;
    return idx == -1 ? 0 : 1;
  }

  @override
  Future<int> hapusMataKuliah(
    int id, {
    bool hapusTugasTerkait = false,
  }) async {
    _courses.removeWhere((c) => c.id == id);
    return 1;
  }
}

void main() {
  testWidgets(
    'DaftarMataKuliahScreen menampilkan empty state lalu menyimpan mata kuliah baru melalui form',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mkVM = MataKuliahViewModel(repository: _FakeCourseRepo(const []));

      await tester.pumpWidget(
        ChangeNotifierProvider<MataKuliahViewModel>.value(
          value: mkVM,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const DaftarMataKuliahScreen(showBottomNavigation: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada mata kuliah'), findsOneWidget);

      // Navigasi ke TambahMataKuliahScreen dari FAB.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(TambahMataKuliahScreen), findsOneWidget);

      // Validasi form kosong.
      await tester.ensureVisible(find.text('Simpan Mata Kuliah'));
      await tester.tap(find.text('Simpan Mata Kuliah'));
      await tester.pumpAndSettle();
      expect(find.text('Nama mata kuliah wajib diisi.'), findsOneWidget);
      expect(find.text('Kode wajib diisi.'), findsOneWidget);
      expect(find.text('Nama dosen pengampu wajib diisi.'), findsOneWidget);

      // Isi form dengan valid.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Pemrograman Web Lanjut');
      await tester.enterText(fields.at(1), 'TIF312');
      await tester.enterText(fields.at(2), 'Budi Santoso, S.Kom., M.T.');

      await tester.ensureVisible(find.text('Simpan Mata Kuliah'));
      await tester.tap(find.text('Simpan Mata Kuliah'));
      await tester.pumpAndSettle();

      expect(find.text('Pemrograman Web Lanjut'), findsOneWidget);
      expect(mkVM.mataKuliah.length, 1);
      expect(mkVM.mataKuliah.first.kodeMataKuliah, 'TIF312');
      expect(mkVM.mataKuliah.first.sks, 3);
    },
  );

  testWidgets(
    'DaftarMataKuliahScreen menampilkan SKS, semester, dan progress penyelesaian tugas',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const mk1 = MataKuliah(
        id: 1,
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Perangkat Bergerak',
        namaDosen: 'Bu Sari',
        sks: 3,
        semester: 'Semester 5 - Ganjil 2026',
      );
      const mk2 = MataKuliah(
        id: 2,
        kodeMataKuliah: 'TIF202',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
        sks: 4,
        semester: 'Semester 3 - Ganjil 2026',
      );

      final mkVM = MataKuliahViewModel(
        repository: _FakeCourseRepo(
          const [mk1, mk2],
          stats: {
            1: (total: 4, selesai: 2, terlambat: 1),
            2: (total: 3, selesai: 3, terlambat: 0),
          },
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<MataKuliahViewModel>.value(
          value: mkVM,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const DaftarMataKuliahScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pemrograman Perangkat Bergerak'), findsOneWidget);
      expect(find.text('Basis Data'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1 Terlewati Tenggat'), findsOneWidget);
      expect(find.text('Semua Selesai'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
    },
  );
}
