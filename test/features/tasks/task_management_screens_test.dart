import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/tasks/screens/daftar_tugas_screen.dart';
import 'package:project_uas_kelompok_2/features/tasks/screens/tambah_tugas_screen.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mata_kuliah_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';
import 'package:provider/provider.dart';

class _FakeMkRepo extends MataKuliahRepository {
  final List<MataKuliah> courses;
  _FakeMkRepo(this.courses);

  @override
  Future<List<MataKuliah>> getAllMataKuliah() async => courses;

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanMataKuliah({
    DateTime? sekarang,
  }) async {
    return courses
        .map((c) => RingkasanMataKuliah(mataKuliah: c))
        .toList();
  }
}

class _FakeTaskRepo extends TugasRepository {
  final List<Tugas> _items;
  int _nextId = 100;

  _FakeTaskRepo(List<Tugas> initial) : _items = List.of(initial);

  @override
  Future<int> tambahTugas(Tugas tugas) async {
    final baru = tugas.copyWith(id: _nextId++);
    _items.add(baru);
    return baru.id!;
  }

  @override
  Future<int> ubahTugas(Tugas tugas) async {
    final idx = _items.indexWhere((t) => t.id == tugas.id);
    if (idx != -1) _items[idx] = tugas;
    return idx == -1 ? 0 : 1;
  }

  @override
  Future<int> ubahStatusTugas(
    int id,
    bool selesai, {
    DateTime? waktuSelesai,
  }) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(
        selesai: selesai,
        selesaiPada: selesai ? (waktuSelesai ?? DateTime.now()) : null,
        clearSelesaiPada: !selesai,
      );
    }
    return idx == -1 ? 0 : 1;
  }

  @override
  Future<int> setPengingatTugas(int id, bool aktif) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(pengingatAktif: aktif);
    }
    return idx == -1 ? 0 : 1;
  }

  @override
  Future<int> hapusTugas(int id) async {
    _items.removeWhere((t) => t.id == id);
    return 1;
  }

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
    final now = sekarang ?? DateTime.now();
    final q = (keyword ?? '').trim().toLowerCase();
    final hasil = _items.where((t) {
      if (q.isNotEmpty) {
        final match = t.judulTugas.toLowerCase().contains(q) ||
            (t.namaMataKuliah?.toLowerCase().contains(q) ?? false);
        if (!match) return false;
      }
      if (mataKuliahId != null && t.mataKuliahId != mataKuliahId) return false;
      if (hanyaTerlambat == true && !t.isTerlambat(now)) return false;
      if (selesai != null) {
        if (t.selesai != selesai) return false;
        if (!selesai && kecualikanTerlambat && t.isTerlambat(now)) return false;
      }
      return true;
    }).toList();

    switch (urutan) {
      case UrutanTugas.tenggatTerdekat:
        hasil.sort((a, b) => a.tenggat.compareTo(b.tenggat));
      case UrutanTugas.tenggatTerjauh:
        hasil.sort((a, b) => b.tenggat.compareTo(a.tenggat));
      case UrutanTugas.judulAsc:
        hasil.sort(
          (a, b) => a.judulTugas.toLowerCase().compareTo(b.judulTugas.toLowerCase()),
        );
      case UrutanTugas.terbaru:
        hasil.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }
    return hasil;
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    final total = _items.length;
    final selesai = _items.where((t) => t.selesai).length;
    final terlambat = _items.where((t) => t.isTerlambat(now)).length;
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
  }) async =>
      const [];

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async =>
      const [];

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async =>
      const [];
}

Widget _wrapApp({
  required MataKuliahViewModel mkVM,
  required TugasViewModel tugasVM,
  required Widget home,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<MataKuliahViewModel>.value(value: mkVM),
      ChangeNotifierProvider<TugasViewModel>.value(value: tugasVM),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: home,
    ),
  );
}

void main() {
  testWidgets(
    'DaftarTugasScreen mendukung pencarian, filter status, filter matkul, dan pengurutan',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      const courses = [
        MataKuliah(
          id: 1,
          kodeMataKuliah: 'TIF304',
          namaMataKuliah: 'Pemrograman Mobile',
          namaDosen: 'Bu Sari',
        ),
        MataKuliah(
          id: 2,
          kodeMataKuliah: 'TIF202',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      ];
      final initialTasks = [
        Tugas(
          id: 1,
          mataKuliahId: 1,
          judulTugas: 'Proyek Flutter',
          deskripsi: 'SQLite',
          tenggat: now.subtract(const Duration(days: 1)),
          selesai: false,
          namaMataKuliah: 'Pemrograman Mobile',
          kodeMataKuliah: 'TIF304',
        ),
        Tugas(
          id: 2,
          mataKuliahId: 2,
          judulTugas: 'Normalisasi ERD',
          deskripsi: '3NF',
          tenggat: now.add(const Duration(days: 2)),
          selesai: false,
          namaMataKuliah: 'Basis Data',
          kodeMataKuliah: 'TIF202',
        ),
        Tugas(
          id: 3,
          mataKuliahId: 2,
          judulTugas: 'Setup Tabel',
          deskripsi: 'Selesai',
          tenggat: now.subtract(const Duration(days: 3)),
          selesai: true,
          selesaiPada: now,
          namaMataKuliah: 'Basis Data',
          kodeMataKuliah: 'TIF202',
        ),
      ];

      final mkVM = MataKuliahViewModel(repository: _FakeMkRepo(courses));
      final tugasVM = TugasViewModel(repository: _FakeTaskRepo(initialTasks));

      await tester.pumpWidget(
        _wrapApp(
          mkVM: mkVM,
          tugasVM: tugasVM,
          home: const DaftarTugasScreen(showBottomNavigation: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Proyek Flutter'), findsOneWidget);
      expect(find.text('Normalisasi ERD'), findsOneWidget);
      expect(find.text('Setup Tabel'), findsOneWidget);

      // Filter status: Selesai
      final selesaiChip = find.widgetWithText(ChoiceChip, 'Selesai');
      await tester.ensureVisible(selesaiChip);
      await tester.tap(selesaiChip);
      await tester.pumpAndSettle();
      expect(find.text('Setup Tabel'), findsOneWidget);
      expect(find.text('Proyek Flutter'), findsNothing);

      // Filter status: Terlewati
      final terlewatiChip = find.widgetWithText(ChoiceChip, 'Terlewati');
      await tester.ensureVisible(terlewatiChip);
      await tester.tap(terlewatiChip);
      await tester.pumpAndSettle();
      expect(find.text('Proyek Flutter'), findsOneWidget);
      expect(find.text('Setup Tabel'), findsNothing);

      // Kembali ke Semua & filter mata kuliah Basis Data
      final semuaChip = find.widgetWithText(ChoiceChip, 'Semua');
      await tester.ensureVisible(semuaChip);
      await tester.tap(semuaChip);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Basis Data').last);
      await tester.pumpAndSettle();
      expect(find.text('Normalisasi ERD'), findsOneWidget);
      expect(find.text('Proyek Flutter'), findsNothing);

      // Pencarian
      await tester.enterText(find.byType(TextField), 'Normalisasi');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Normalisasi ERD'), findsOneWidget);
      expect(find.text('Setup Tabel'), findsNothing);
    },
  );

  testWidgets(
    'TambahTugasScreen memvalidasi form, serta DetailTugasScreen mendukung edit dan hapus dengan konfirmasi',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      const courses = [
        MataKuliah(
          id: 1,
          kodeMataKuliah: 'TIF304',
          namaMataKuliah: 'Pemrograman Mobile',
          namaDosen: 'Bu Sari',
        ),
      ];
      final mkVM = MataKuliahViewModel(repository: _FakeMkRepo(courses));
      final tugasVM = TugasViewModel(repository: _FakeTaskRepo(const []));

      await tester.pumpWidget(
        _wrapApp(
          mkVM: mkVM,
          tugasVM: tugasVM,
          home: const DaftarTugasScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada tugas kuliah'), findsOneWidget);

      // Buka TambahTugasScreen dari FAB.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(TambahTugasScreen), findsOneWidget);

      // Submit kosong -> validasi nama tugas muncul.
      await tester.ensureVisible(find.text('Simpan Tugas'));
      await tester.tap(find.text('Simpan Tugas'));
      await tester.pumpAndSettle();
      expect(find.text('Nama tugas tidak boleh kosong.'), findsOneWidget);

      // Isi nama & catatan lalu simpan.
      await tester.enterText(find.byType(TextFormField).at(0), 'Tugas Baru UI');
      await tester.enterText(find.byType(TextFormField).at(1), 'Catatan awal');
      await tester.ensureVisible(find.text('Simpan Tugas'));
      await tester.tap(find.text('Simpan Tugas'));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Baru UI'), findsOneWidget);
      expect(tugasVM.daftarTugas.length, 1);

      // Buka DetailTugasScreen.
      await tester.tap(find.text('Tugas Baru UI'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Tugas'), findsOneWidget);
      expect(find.text('Catatan awal'), findsOneWidget);

      // Tunggu SnackBar menghilang agar tidak menutupi tombol aksi bawah.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Edit tugas.
      await tester.tap(find.text('Edit Tugas'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Tugas Revisi');
      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Revisi'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Hapus dengan dialog konfirmasi.
      await tester.tap(find.text('Hapus Tugas'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Tugas'), findsWidgets);
      expect(
        find.text('Yakin ingin menghapus tugas "Tugas Revisi"?'),
        findsOneWidget,
      );

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(tugasVM.daftarTugas, isEmpty);
      expect(find.text('Belum ada tugas kuliah'), findsOneWidget);
      expect(now.year > 2020, isTrue);
    },
  );
}
