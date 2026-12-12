import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/main.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mahasiswa_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/mata_kuliah_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets(
    'A. daftar mata kuliah membaca SKS, dosen, semester, dan ringkasan dari SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;

      final viewModel = (await tester.runAsync(() async {
        await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF304',
            namaMataKuliah: 'Pemrograman Perangkat Bergerak',
            namaDosen: 'Bu Sari',
            sks: 4,
            semester: 'Ganjil 2026',
          ),
        );

        final mataKuliah = await fixture.mataKuliahRepo.getAllMataKuliah();
        final sekarang = DateTime.now();
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mataKuliah.first.id!,
            judulTugas: 'Tugas Selesai',
            deskripsi: 'Sudah dikumpulkan',
            tenggat: sekarang.subtract(const Duration(days: 1)),
            selesai: true,
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mataKuliah.first.id!,
            judulTugas: 'Tugas Aktif',
            deskripsi: 'Belum dikumpulkan',
            tenggat: sekarang.add(const Duration(days: 2)),
          ),
        );

        final vm = MataKuliahViewModel(repository: fixture.mataKuliahRepo);
        await vm.loadMataKuliah();
        return vm;
      }))!;

      await _pumpPage(tester, const CoursesPage(), mataKuliah: viewModel);

      expect(find.text('Pemrograman Perangkat Bergerak'), findsOneWidget);
      expect(find.textContaining('TIF304 • 4 SKS'), findsOneWidget);
      expect(find.textContaining('Bu Sari • Ganjil 2026'), findsOneWidget);
      expect(find.textContaining('2 tugas • 1 selesai • 50%'), findsOneWidget);
    },
  );

  test(
    'A. tambah mata kuliah melalui viewmodel tersimpan di SQLite',
    () async {
      final fixture = await _Fixture.create();
      final viewModel = MataKuliahViewModel(repository: fixture.mataKuliahRepo);
      await viewModel.loadMataKuliah();

      final berhasil = await viewModel.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'TIF411',
          namaMataKuliah: 'Keamanan Aplikasi',
          namaDosen: 'Pak Rahman',
          sks: 2,
          semester: 'Genap 2026',
        ),
      );

      expect(berhasil, isTrue);
      final hasil = await fixture.mataKuliahRepo.getAllMataKuliah();
      expect(hasil.length, 1);
      expect(hasil.first.kodeMataKuliah, 'TIF411');
      expect(hasil.first.sks, 2);
      expect(hasil.first.namaDosen, 'Pak Rahman');
      expect(hasil.first.semester, 'Genap 2026');
    },
  );

  testWidgets(
    'B. daftar tugas membaca judul, mata kuliah, tanggal-jam, dan status dari SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF304',
            namaMataKuliah: 'Pemrograman Perangkat Bergerak',
            namaDosen: 'Bu Sari',
          ),
        );

        final sekarang = DateTime.now();
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Mendatang',
            deskripsi: 'Tenggat masih jauh',
            tenggat: DateTime(2026, 12, 20, 14, 30),
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Terlambat',
            deskripsi: 'Sudah melewati tenggat',
            tenggat: sekarang.subtract(const Duration(days: 2)),
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Selesai',
            deskripsi: 'Sudah selesai',
            tenggat: sekarang.subtract(const Duration(days: 3)),
            selesai: true,
          ),
        );

        final vm = TugasViewModel(repository: fixture.tugasRepo);
        await vm.loadTugas();
        return vm;
      }))!;

      await _pumpPage(tester, const TasksPage(), tugas: viewModel);

      expect(find.text('Tugas Mendatang'), findsOneWidget);
      expect(find.text('Tugas Terlambat'), findsOneWidget);
      expect(find.text('Tugas Selesai'), findsOneWidget);
      expect(
        find.text('Pemrograman Perangkat Bergerak'),
        findsNWidgets(3),
      );
      expect(find.text('20 Dec 2026, 14:30'), findsOneWidget);

      expect(
        find.descendant(
          of: _taskCard('Tugas Terlambat'),
          matching: find.text('Terlambat'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _taskCard('Tugas Selesai'),
          matching: find.text('Selesai'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _taskCard('Tugas Mendatang'),
          matching: find.text('Belum selesai'),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).first, 'Mendatang');
      await tester.pump();

      expect(find.text('Tugas Mendatang'), findsOneWidget);
      expect(find.text('Tugas Terlambat'), findsNothing);
      expect(find.text('Tugas Selesai'), findsNothing);
    },
  );

  testWidgets(
    'C. form tambah tugas menyimpan judul, mata kuliah, catatan, jam, dan status ke SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModels = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF202',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
            sks: 3,
            semester: 'Ganjil 2026',
          ),
        );

        final mataKuliahVM = MataKuliahViewModel(
          repository: fixture.mataKuliahRepo,
        );
        await mataKuliahVM.loadMataKuliah();

        final tugasVM = TugasViewModel(repository: fixture.tugasRepo);
        await tugasVM.loadTugas();

        return (mataKuliah: mataKuliahVM, tugas: tugasVM, mkId: mkId);
      }))!;

      final mataKuliahViewModel = viewModels.mataKuliah;
      final tugasViewModel = viewModels.tugas;
      final mkId = viewModels.mkId;

      await _pumpPage(
        tester,
        Builder(
          builder: (context) {
            return Center(
              child: ElevatedButton(
                onPressed: () => showTaskDialog(context),
                child: const Text('Buka Form'),
              ),
            );
          },
        ),
        mataKuliah: mataKuliahViewModel,
        tugas: tugasViewModel,
      );

      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Tugas'), findsOneWidget);
      expect(find.text('Jam Tenggat'), findsOneWidget);
      expect(find.text('Status Tugas'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Tugas Baru dari UI',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Catatan dari form',
      );
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();

      expect(find.text('Selesai'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.tap(find.text('Simpan'));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();

      final hasil = (await tester.runAsync(fixture.tugasRepo.getAllTugas))!;
      expect(hasil.length, 1);
      expect(hasil.first.judulTugas, 'Tugas Baru dari UI');
      expect(hasil.first.deskripsi, 'Catatan dari form');
      expect(hasil.first.mataKuliahId, mkId);
      expect(hasil.first.namaMataKuliah, 'Basis Data');
      expect(hasil.first.selesai, isTrue);
      expect(hasil.first.selesaiPada, isNotNull);
      expect(hasil.first.tenggat.second, 0);
      expect(hasil.first.tenggat.millisecond, 0);
      expect(hasil.first.tenggat.isAfter(DateTime.now()), isTrue);

      expect(tugasViewModel.tugas.length, 1);
      expect(find.text('Tambah Tugas'), findsNothing);
    },
  );

  test(
    'A. ubah dan hapus mata kuliah melalui viewmodel tersimpan di SQLite',
    () async {
      final fixture = await _Fixture.create();
      final viewModel = MataKuliahViewModel(repository: fixture.mataKuliahRepo);
      await viewModel.loadMataKuliah();

      await viewModel.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'TIF101',
          namaMataKuliah: 'Algoritma',
          namaDosen: 'Pak Budi',
          sks: 3,
          semester: 'Ganjil 2026',
        ),
      );

      final awal = (await fixture.mataKuliahRepo.getAllMataKuliah()).single;

      final berhasilUbah = await viewModel.ubahMataKuliah(
        MataKuliah(
          id: awal.id,
          kodeMataKuliah: 'TIF101',
          namaMataKuliah: 'Algoritma dan Struktur Data',
          namaDosen: 'Pak Budi Santoso',
          sks: 4,
          semester: 'Ganjil 2026',
        ),
      );

      expect(berhasilUbah, isTrue);
      final setelahUbah = (await fixture.mataKuliahRepo.getAllMataKuliah())
          .single;
      expect(setelahUbah.id, awal.id);
      expect(setelahUbah.namaMataKuliah, 'Algoritma dan Struktur Data');
      expect(setelahUbah.namaDosen, 'Pak Budi Santoso');
      expect(setelahUbah.sks, 4);

      final berhasilHapus = await viewModel.hapusMataKuliah(awal.id!);

      expect(berhasilHapus, isTrue);
      expect(await fixture.mataKuliahRepo.getAllMataKuliah(), isEmpty);
    },
  );

  testWidgets(
    'B. filter status tugas memakai data SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF304',
            namaMataKuliah: 'Pemrograman Perangkat Bergerak',
            namaDosen: 'Bu Sari',
          ),
        );

        final sekarang = DateTime.now();
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Selesai',
            deskripsi: 'Sudah selesai',
            tenggat: sekarang.subtract(const Duration(days: 3)),
            selesai: true,
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Terlambat',
            deskripsi: 'Sudah melewati tenggat',
            tenggat: sekarang.subtract(const Duration(days: 2)),
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Aktif',
            deskripsi: 'Masih dikerjakan',
            tenggat: sekarang.add(const Duration(days: 3)),
          ),
        );

        final vm = TugasViewModel(repository: fixture.tugasRepo);
        await vm.loadTugas();
        return vm;
      }))!;

      await _pumpPage(tester, const TasksPage(), tugas: viewModel);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Selesai'), findsOneWidget);
      expect(find.text('Tugas Terlambat'), findsNothing);
      expect(find.text('Tugas Aktif'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Terlambat'));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Terlambat'), findsOneWidget);
      expect(find.text('Tugas Selesai'), findsNothing);
      expect(find.text('Tugas Aktif'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Belum Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Terlambat'), findsOneWidget);
      expect(find.text('Tugas Aktif'), findsOneWidget);
      expect(find.text('Tugas Selesai'), findsNothing);
    },
  );

  testWidgets(
    'D. edit tugas memuat detail terbaru dan memperbarui baris yang sama tanpa duplikat',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final data = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF202',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
          ),
        );
        final tugasId = await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Judul Lama',
            deskripsi: 'Deskripsi Lama',
            tenggat: DateTime(2026, 12, 20, 14, 30),
          ),
        );

        final mataKuliahVM = MataKuliahViewModel(
          repository: fixture.mataKuliahRepo,
        );
        await mataKuliahVM.loadMataKuliah();

        final tugasVM = TugasViewModel(repository: fixture.tugasRepo);
        await tugasVM.loadTugas();

        return (
          mataKuliah: mataKuliahVM,
          tugas: tugasVM,
          id: tugasId,
        );
      }))!;

      await _pumpPage(
        tester,
        const TasksPage(),
        mataKuliah: data.mataKuliah,
        tugas: data.tugas,
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await _tungguAsync(tester);

      expect(find.text('Edit Tugas'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Judul Lama'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Deskripsi Lama'),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Judul Baru');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Deskripsi Baru',
      );

      await _tapAsync(tester, find.text('Perbarui'));

      expect(find.text('Edit Tugas'), findsNothing);

      final hasil = (await tester.runAsync(fixture.tugasRepo.getAllTugas))!;
      expect(hasil.length, 1);
      expect(hasil.single.id, data.id);
      expect(hasil.single.judulTugas, 'Judul Baru');
      expect(hasil.single.deskripsi, 'Deskripsi Baru');
      expect(find.text('Judul Baru'), findsOneWidget);
    },
  );

  testWidgets(
    'E. hapus tugas menghapus baris SQLite setelah konfirmasi',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF202',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Akan Dihapus',
            deskripsi: 'Data sementara',
            tenggat: DateTime(2026, 12, 20, 14, 30),
          ),
        );

        final vm = TugasViewModel(repository: fixture.tugasRepo);
        await vm.loadTugas();
        return vm;
      }))!;

      await _pumpPage(tester, const TasksPage(), tugas: viewModel);
      expect(find.text('Tugas Akan Dihapus'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Tugas'), findsOneWidget);
      expect(
        find.textContaining('Yakin ingin menghapus tugas'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      // Menunggu hapus tugas dan seluruh query ringkasan selesai, lalu UI
      // dibangun ulang oleh notifikasi TugasViewModel.
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        if (find.byType(TaskCard).evaluate().isEmpty) break;
      }

      final hasil = (await tester.runAsync(fixture.tugasRepo.getAllTugas))!;
      expect(hasil, isEmpty);
      expect(viewModel.tugas, isEmpty);

      await tester.pumpAndSettle();

      expect(find.byType(TaskCard), findsNothing);
      expect(find.text('Hapus Tugas'), findsNothing);
      expect(find.text('Tugas Akan Dihapus'), findsNothing);
      expect(find.text('Tugas tidak ditemukan'), findsOneWidget);
    },
  );

  testWidgets(
    'F. checkbox status tugas menyimpan selesai dan selesaiPada dua arah',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF202',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkId,
            judulTugas: 'Tugas Status',
            deskripsi: 'Uji checkbox',
            tenggat: DateTime(2026, 12, 20, 14, 30),
          ),
        );

        final vm = TugasViewModel(repository: fixture.tugasRepo);
        await vm.loadTugas();
        return vm;
      }))!;

      await _pumpPage(tester, const TasksPage(), tugas: viewModel);

      final checkbox = find.descendant(
        of: _taskCard('Tugas Status'),
        matching: find.byType(Checkbox),
      );

      expect(tester.widget<Checkbox>(checkbox).value, isFalse);

      await _tapAsync(tester, checkbox);

      var hasil = (await tester.runAsync(fixture.tugasRepo.getAllTugas))!
          .single;
      expect(hasil.selesai, isTrue);
      expect(hasil.selesaiPada, isNotNull);
      expect(tester.widget<Checkbox>(checkbox).value, isTrue);
      expect(
        find.descendant(
          of: _taskCard('Tugas Status'),
          matching: find.text('Selesai'),
        ),
        findsOneWidget,
      );

      await _tapAsync(tester, checkbox);

      hasil = (await tester.runAsync(fixture.tugasRepo.getAllTugas))!.single;
      expect(hasil.selesai, isFalse);
      expect(hasil.selesaiPada, isNull);
      expect(tester.widget<Checkbox>(checkbox).value, isFalse);
      expect(
        find.descendant(
          of: _taskCard('Tugas Status'),
          matching: find.text('Belum selesai'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'G. dashboard menampilkan ringkasan, statistik bulanan, mata kuliah, dan tugas terdekat dari SQLite',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModels = (await tester.runAsync(() async {
        final mkBasisData = await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF202',
            namaMataKuliah: 'Basis Data',
            namaDosen: 'Pak Andi',
            sks: 3,
            semester: 'Ganjil 2026',
          ),
        );
        await fixture.mataKuliahRepo.tambahMataKuliah(
          const MataKuliah(
            kodeMataKuliah: 'TIF305',
            namaMataKuliah: 'Jaringan Komputer',
            namaDosen: 'Bu Rina',
            sks: 3,
            semester: 'Ganjil 2026',
          ),
        );

        final sekarang = DateTime.now();
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkBasisData,
            judulTugas: 'Tugas Selesai',
            deskripsi: 'Sudah dikumpulkan',
            tenggat: sekarang.subtract(const Duration(days: 1)),
            selesai: true,
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkBasisData,
            judulTugas: 'Tugas Terlambat',
            deskripsi: 'Belum dikumpulkan',
            tenggat: sekarang.subtract(const Duration(days: 2)),
          ),
        );
        await fixture.tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: mkBasisData,
            judulTugas: 'Tugas Mendatang',
            deskripsi: 'Tenggat masih jauh',
            tenggat: sekarang.add(const Duration(days: 5)),
          ),
        );

        final tugasVM = TugasViewModel(repository: fixture.tugasRepo);
        await tugasVM.loadTugas();

        final mataKuliahVM = MataKuliahViewModel(
          repository: fixture.mataKuliahRepo,
        );
        await mataKuliahVM.loadMataKuliah();

        return (tugas: tugasVM, mataKuliah: mataKuliahVM);
      }))!;

      await _pumpPage(
        tester,
        const DashboardPage(),
        tugas: viewModels.tugas,
        mataKuliah: viewModels.mataKuliah,
      );

      expect(find.descendant(
        of: _statCard('Total Tugas'),
        matching: find.text('3'),
      ), findsOneWidget);
      expect(find.descendant(
        of: _statCard('Selesai'),
        matching: find.text('1 (33%)'),
      ), findsOneWidget);
      expect(find.descendant(
        of: _statCard('Belum Selesai'),
        matching: find.text('2'),
      ), findsOneWidget);
      expect(find.descendant(
        of: _statCard('Terlambat'),
        matching: find.text('1'),
      ), findsOneWidget);

      const namaBulan = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final labelBulan = namaBulan[DateTime.now().month - 1];
      expect(find.textContaining('$labelBulan 1/3'), findsOneWidget);

      expect(find.text('2 Mata Kuliah'), findsOneWidget);
      expect(
        find.text('3 tugas • 33% selesai'),
        findsOneWidget,
      );

      expect(find.text('Tugas Terdekat'), findsOneWidget);
      expect(find.text('Tugas Terlambat'), findsOneWidget);
      expect(find.text('Tugas Mendatang'), findsOneWidget);
      expect(find.text('Tugas Selesai'), findsNothing);
    },
  );

  testWidgets(
    'G. edit profil memperbarui profil yang sama di SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        await fixture.mahasiswaRepo.simpanProfilMahasiswa(
          const Mahasiswa(
            nama: 'Nama Lama',
            nim: '362558300000',
            namaKampus: 'Kampus Lama',
          ),
        );

        final vm = MahasiswaViewModel(repository: fixture.mahasiswaRepo);
        await vm.loadProfil();
        return vm;
      }))!;

      await _pumpPage(tester, const ProfilePage(), mahasiswa: viewModel);

      expect(find.text('Nama Lama'), findsOneWidget);
      expect(find.text('362558300000'), findsOneWidget);
      expect(find.text('Kampus Lama'), findsOneWidget);

      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Edit Profil'), findsNWidgets(2));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Nama Baru',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        '362558399999',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Kampus Baru',
      );

      await _tapAsync(tester, find.text('Simpan'));

      expect(find.byType(AlertDialog), findsNothing);

      final profil = (await tester.runAsync(
        fixture.mahasiswaRepo.getProfilMahasiswa,
      ))!;
      expect(profil.nama, 'Nama Baru');
      expect(profil.nim, '362558399999');
      expect(profil.namaKampus, 'Kampus Baru');
      expect(
        await tester.runAsync(fixture.mahasiswaRepo.sudahLogin),
        isTrue,
      );

      expect(viewModel.profil!.nama, 'Nama Baru');
      expect(find.text('Nama Baru'), findsOneWidget);
      expect(find.text('362558399999'), findsOneWidget);
      expect(find.text('Kampus Baru'), findsOneWidget);
    },
  );

  testWidgets(
    'G. melengkapi profil saat database masih kosong lalu tersimpan di SQLite',
    (tester) async {
      final fixture = (await tester.runAsync(_Fixture.create))!;
      final viewModel = (await tester.runAsync(() async {
        final vm = MahasiswaViewModel(repository: fixture.mahasiswaRepo);
        await vm.loadProfil();
        return vm;
      }))!;

      expect(viewModel.profil, isNull);

      await _pumpPage(tester, const ProfilePage(), mahasiswa: viewModel);

      expect(find.text('Profil Mahasiswa'), findsOneWidget);
      expect(find.text('Belum tersedia'), findsNWidgets(2));

      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi Profil'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Mahasiswa Baru',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        '362558311111',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Politeknik Negeri Banyuwangi',
      );

      await _tapAsync(tester, find.text('Simpan'));

      expect(find.byType(AlertDialog), findsNothing);

      final profil = (await tester.runAsync(
        fixture.mahasiswaRepo.getProfilMahasiswa,
      ))!;
      expect(profil.nama, 'Mahasiswa Baru');
      expect(profil.nim, '362558311111');
      expect(profil.namaKampus, 'Politeknik Negeri Banyuwangi');

      expect(viewModel.sudahLogin, isTrue);
      expect(find.text('Mahasiswa Baru'), findsOneWidget);
      expect(find.text('362558311111'), findsOneWidget);
    },
  );

  test(
    'J. data mata kuliah, tugas, dan profil tetap ada setelah database dibuka ulang',
    () async {
      final fixture = await _Fixture.create();

      final mkId = await fixture.mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'TIF202',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
          sks: 3,
          semester: 'Ganjil 2026',
        ),
      );
      await fixture.tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Tugas Persisten',
          deskripsi: 'Harus tetap ada',
          tenggat: DateTime(2026, 12, 20, 14, 30),
        ),
      );
      await fixture.mahasiswaRepo.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: 'Nama Persisten',
          nim: '362558322222',
          namaKampus: 'Kampus Persisten',
        ),
      );

      await fixture.appDatabase.close();

      final dibukaUlang = AppDatabase.withPath(
        p.join(fixture.directory.path, 'taskora_ui.db'),
      );
      addTearDown(dibukaUlang.close);

      final mataKuliahRepo = MataKuliahRepository(appDatabase: dibukaUlang);
      final tugasRepo = TugasRepository(appDatabase: dibukaUlang);
      final mahasiswaRepo = MahasiswaRepository(appDatabase: dibukaUlang);

      final courses = await mataKuliahRepo.getAllMataKuliah();
      final tasks = await tugasRepo.getAllTugas();
      final profil = await mahasiswaRepo.getProfilMahasiswa();

      expect(courses.single.namaMataKuliah, 'Basis Data');
      expect(courses.single.sks, 3);
      expect(tasks.single.judulTugas, 'Tugas Persisten');
      expect(tasks.single.mataKuliahId, mkId);
      expect(profil!.nama, 'Nama Persisten');
      expect(profil.nim, '362558322222');
      expect(profil.namaKampus, 'Kampus Persisten');
    },
  );
}

Finder _taskCard(String judul) {
  return find.byWidgetPredicate(
    (widget) => widget is TaskCard && widget.tugas.judulTugas == judul,
  );
}

Finder _statCard(String judul) {
  return find.byWidgetPredicate(
    (widget) => widget is StatCard && widget.title == judul,
  );
}

Future<void> _tapAsync(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pumpAndSettle();
}

Future<void> _tungguAsync(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPage(
  WidgetTester tester,
  Widget page, {
  MahasiswaViewModel? mahasiswa,
  MataKuliahViewModel? mataKuliah,
  TugasViewModel? tugas,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        if (mahasiswa != null)
          ChangeNotifierProvider<MahasiswaViewModel>.value(value: mahasiswa),
        if (mataKuliah != null)
          ChangeNotifierProvider<MataKuliahViewModel>.value(value: mataKuliah),
        if (tugas != null)
          ChangeNotifierProvider<TugasViewModel>.value(value: tugas),
      ],
      child: MaterialApp(home: Scaffold(body: page)),
    ),
  );
  await tester.pumpAndSettle();
}

class _Fixture {
  final Directory directory;
  final AppDatabase appDatabase;
  final MahasiswaRepository mahasiswaRepo;
  final MataKuliahRepository mataKuliahRepo;
  final TugasRepository tugasRepo;

  _Fixture({
    required this.directory,
    required this.appDatabase,
    required this.mahasiswaRepo,
    required this.mataKuliahRepo,
    required this.tugasRepo,
  });

  static Future<_Fixture> create() async {
    final directory = Directory.systemTemp.createTempSync('taskora_ui_db_');
    final appDatabase = AppDatabase.withPath(
      p.join(directory.path, 'taskora_ui.db'),
    );
    final database = await appDatabase.database;

    // Data awal skema dibersihkan agar setiap skenario hanya memakai
    // data yang benar-benar disiapkan oleh test.
    await database.delete('tugas');
    await database.delete('mata_kuliah');
    await database.delete('mahasiswa');

    final fixture = _Fixture(
      directory: directory,
      appDatabase: appDatabase,
      mahasiswaRepo: MahasiswaRepository(appDatabase: appDatabase),
      mataKuliahRepo: MataKuliahRepository(appDatabase: appDatabase),
      tugasRepo: TugasRepository(appDatabase: appDatabase),
    );

    addTearDown(() async {
      await appDatabase.close();
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });

    return fixture;
  }
}
