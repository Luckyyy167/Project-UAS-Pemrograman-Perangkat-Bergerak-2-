import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/reminder/screens/notifikasi_pengingat_screen.dart';
import 'package:project_uas_kelompok_2/models/pengaturan_pengingat.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/pengingat_viewmodel.dart';
import 'package:provider/provider.dart';

class _FakePengaturanRepo extends PengaturanPengingatRepository {
  PengaturanPengingat _pengaturan = const PengaturanPengingat(
    id: 1,
    pengingatAktif: true,
    jamSebelum: 24,
  );

  @override
  Future<PengaturanPengingat> getPengaturan() async => _pengaturan;

  @override
  Future<int> setPengingatOtomatisAktif(
    bool aktif, {
    DateTime? waktuSekarang,
  }) async {
    _pengaturan = _pengaturan.copyWith(pengingatAktif: aktif);
    return 1;
  }
}

class _FakeNotifTugasRepo extends TugasRepository {
  final List<Tugas> _items;
  final _FakePengaturanRepo _pengaturanRepo;

  _FakeNotifTugasRepo(List<Tugas> initial, this._pengaturanRepo)
      : _items = List.of(initial);

  @override
  Future<DataNotifikasiPengingat> getDataNotifikasiPengingat({
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    final pengaturan = await _pengaturanRepo.getPengaturan();

    final terlewati = <Tugas>[];
    final h1 = <Tugas>[];
    final terjadwal = <Tugas>[];
    final selesai = <Tugas>[];

    for (final t in _items) {
      switch (t.kategoriPengingat(
        jamSebelum: pengaturan.jamSebelum,
        sekarang: now,
      )) {
        case KategoriPengingatTugas.terlewatiTenggat:
          terlewati.add(t);
        case KategoriPengingatTugas.pengingatH1:
          h1.add(t);
        case KategoriPengingatTugas.terjadwal:
          terjadwal.add(t);
        case KategoriPengingatTugas.selesai:
          selesai.add(t);
      }
    }

    return DataNotifikasiPengingat(
      pengaturan: pengaturan,
      terlewatiTenggat: terlewati,
      mendekatiTenggat: h1,
      terjadwal: terjadwal,
      selesai: selesai,
    );
  }

  @override
  Future<int> tandaiNotifikasiDibaca(int id) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(notifikasiDibaca: true);
    }
    return 1;
  }

  @override
  Future<int> tandaiSemuaNotifikasiDibaca({DateTime? sekarang}) async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(notifikasiDibaca: true);
    }
    return _items.length;
  }
}

void main() {
  testWidgets(
    'NotifikasiPengingatScreen menampilkan empty state ketika tidak ada tugas',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final pengaturanRepo = _FakePengaturanRepo();
      final vm = PengingatViewModel(
        pengaturanRepository: pengaturanRepo,
        tugasRepository: _FakeNotifTugasRepo(const [], pengaturanRepo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<PengingatViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotifikasiPengingatScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada notifikasi pengingat'), findsOneWidget);
      expect(find.text('Pengingat Otomatis H-1 Aktif'), findsOneWidget);
    },
  );

  testWidgets(
    'NotifikasiPengingatScreen menampilkan 4 kelompok, tandai dibaca, toggle H-1, dan navigasi detail',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      final tasks = [
        Tugas(
          id: 1,
          mataKuliahId: 1,
          judulTugas: 'Proyek Terlewat',
          deskripsi: 'Telat',
          tenggat: now.subtract(const Duration(days: 2)),
          namaMataKuliah: 'Pemrograman Mobile',
        ),
        Tugas(
          id: 2,
          mataKuliahId: 1,
          judulTugas: 'Tugas H-1',
          deskripsi: 'Besok',
          tenggat: now.add(const Duration(hours: 10)),
          namaMataKuliah: 'Basis Data',
        ),
        Tugas(
          id: 3,
          mataKuliahId: 1,
          judulTugas: 'Tugas Terjadwal',
          deskripsi: 'Minggu depan',
          tenggat: now.add(const Duration(days: 4)),
          namaMataKuliah: 'RPL',
        ),
        Tugas(
          id: 4,
          mataKuliahId: 1,
          judulTugas: 'Tugas Selesai',
          deskripsi: 'Done',
          tenggat: now.subtract(const Duration(days: 1)),
          selesai: true,
          notifikasiDibaca: true,
          namaMataKuliah: 'Jaringan Komputer',
        ),
      ];

      final pengaturanRepo = _FakePengaturanRepo();
      final vm = PengingatViewModel(
        pengaturanRepository: pengaturanRepo,
        tugasRepository: _FakeNotifTugasRepo(tasks, pengaturanRepo),
      );
      Tugas? tappedTask;

      await tester.pumpWidget(
        ChangeNotifierProvider<PengingatViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: NotifikasiPengingatScreen(
              onTaskTap: (t) => tappedTask = t,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 4 kelompok tampil
      expect(find.text('Terlewat'), findsWidgets);
      expect(find.text('Pengingat H-1'), findsWidgets);
      expect(find.text('Tenggat Terjadwal'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Selesai'), findsWidgets);

      // Kembali ke atas, uji toggle H-1 & Tandai Dibaca.
      await tester.drag(find.byType(ListView), const Offset(0, 350));
      await tester.pumpAndSettle();

      expect(vm.pengaturan.pengingatAktif, isTrue);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(vm.pengaturan.pengingatAktif, isFalse);

      expect(vm.jumlahBelumDibaca, 2);
      await tester.tap(find.text('Tandai Dibaca'));
      await tester.pumpAndSettle();
      expect(vm.jumlahBelumDibaca, 0);

      // Tap item notifikasi membuka detail tugas.
      await tester.tap(find.text('Proyek Terlewat'));
      await tester.pumpAndSettle();
      expect(tappedTask?.id, 1);
    },
  );
}
