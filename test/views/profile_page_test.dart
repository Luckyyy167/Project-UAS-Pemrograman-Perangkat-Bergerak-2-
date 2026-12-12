import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/main.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mahasiswa_viewmodel.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('menampilkan nama, NIM, dan kampus dari SQLite', (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_profile_ui_');
    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'profile_ui.db'));
    addTearDown(() async {
      await appDb.close();
      tempDir.deleteSync(recursive: true);
    });

    final viewModel = await tester.runAsync(() async {
      final repository = MahasiswaRepository(appDatabase: appDb);
      await repository.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '362558302010',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
      );

      final mahasiswaVM = MahasiswaViewModel(repository: repository);
      await mahasiswaVM.loadProfil();
      return mahasiswaVM;
    });

    expect(viewModel, isNotNull);
    await _pumpProfilePage(tester, viewModel!);

    expect(find.text('Lucky Dwi Darmawan'), findsOneWidget);
    expect(find.text('362558302010'), findsOneWidget);
    expect(find.text('Politeknik Negeri Banyuwangi'), findsOneWidget);
  });

  testWidgets('menampilkan penanda jujur saat profil belum tersedia', (
    tester,
  ) async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_profile_ui_');
    final appDb = AppDatabase.withPath(
      p.join(tempDir.path, 'profile_kosong.db'),
    );
    addTearDown(() async {
      await appDb.close();
      tempDir.deleteSync(recursive: true);
    });

    final viewModel = await tester.runAsync(() async {
      final mahasiswaVM = MahasiswaViewModel(
        repository: MahasiswaRepository(appDatabase: appDb),
      );
      await mahasiswaVM.loadProfil();
      return mahasiswaVM;
    });

    expect(viewModel, isNotNull);
    await _pumpProfilePage(tester, viewModel!);

    expect(find.text('Profil Mahasiswa'), findsOneWidget);
    expect(
      find.text('Data profil belum tersedia di database.'),
      findsOneWidget,
    );
    expect(find.text('Belum tersedia'), findsNWidgets(2));
  });

  testWidgets('menampilkan status memuat saat profil sedang dibaca', (
    tester,
  ) async {
    final repository = _RepositoriTertunda();
    final viewModel = MahasiswaViewModel(repository: repository);

    unawaited(viewModel.loadProfil());

    await _pumpProfilePage(tester, viewModel);

    expect(find.text('Memuat profil...'), findsOneWidget);
    expect(find.text('Memuat...'), findsNWidgets(2));

    repository.completer.complete(null);
    await tester.pump();
    await tester.pump();

    expect(find.text('Profil Mahasiswa'), findsOneWidget);
  });

  testWidgets('menampilkan status error saat profil gagal dibaca', (
    tester,
  ) async {
    final viewModel = MahasiswaViewModel(repository: _RepositoriGagal());
    await viewModel.loadProfil();

    await _pumpProfilePage(tester, viewModel);

    expect(find.text('Profil Mahasiswa'), findsOneWidget);
    expect(
      find.text('Data profil gagal dimuat dari database.'),
      findsOneWidget,
    );
    expect(find.text('Gagal dimuat'), findsNWidgets(2));
  });
}

Future<void> _pumpProfilePage(
  WidgetTester tester,
  MahasiswaViewModel viewModel,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<MahasiswaViewModel>.value(
      value: viewModel,
      child: MaterialApp(home: const ProfilePage()),
    ),
  );
  await tester.pump();
}

class _RepositoriTertunda extends MahasiswaRepository {
  final Completer<Mahasiswa?> completer = Completer<Mahasiswa?>();

  @override
  Future<Mahasiswa?> getProfilMahasiswa() => completer.future;
}

class _RepositoriGagal extends MahasiswaRepository {
  @override
  Future<Mahasiswa?> getProfilMahasiswa() async {
    throw StateError('Database gagal dibaca.');
  }
}
