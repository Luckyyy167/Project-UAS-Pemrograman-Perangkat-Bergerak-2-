import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/profile/screens/pengaturan_profil_screen.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mahasiswa_viewmodel.dart';
import 'package:provider/provider.dart';

class _FakeMahasiswaRepository extends MahasiswaRepository {
  Mahasiswa? _profil;

  @override
  Future<bool> sudahLogin() async => _profil != null;

  @override
  Future<Mahasiswa?> getProfilMahasiswa() async => _profil;

  @override
  Future<int> simpanProfilMahasiswa(
    Mahasiswa mahasiswa, {
    DateTime? waktuSekarang,
  }) async {
    _profil = mahasiswa.copyWith(id: 1);
    return 1;
  }

  @override
  Future<int> ubahProfilMahasiswa(
    Mahasiswa mahasiswa, {
    DateTime? waktuSekarang,
  }) async {
    _profil = mahasiswa.copyWith(id: _profil?.id ?? 1);
    return 1;
  }
}

void main() {
  testWidgets(
    'PengaturanProfilScreen menampilkan, memvalidasi, membatalkan, dan memperbarui profil',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final vm = MahasiswaViewModel(repository: _FakeMahasiswaRepository());
      await vm.simpanProfil(
        const Mahasiswa(
          nama: 'Mahasiswa Awal',
          nim: '362355401001',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<MahasiswaViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const PengaturanProfilScreen(showBottomNavigation: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halo, Mahasiswa Awal!'), findsOneWidget);
      expect(find.text('NIM: 362355401001'), findsWidgets);
      expect(find.text('Edit Profil'), findsOneWidget);

      // Masuk mode edit lalu tekan Batal.
      await tester.ensureVisible(find.text('Edit Profil'));
      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Sementara');
      await tester.ensureVisible(find.text('Batal'));
      expect(find.text('Simpan Perubahan'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Mahasiswa Awal!'), findsOneWidget);
      expect(vm.profil?.nama, 'Mahasiswa Awal');

      // Edit lagi dan simpan dengan validasi.
      await tester.ensureVisible(find.text('Edit Profil'));
      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama mahasiswa tidak boleh kosong.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Lucky Dwi');
      await tester.enterText(find.byType(TextFormField).at(1), '362558302010');
      await tester.enterText(find.byType(TextFormField).at(2), 'Poliwangi');
      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Lucky Dwi!'), findsOneWidget);
      expect(vm.profil?.nama, 'Lucky Dwi');
      expect(vm.profil?.nim, '362558302010');
      expect(vm.profil?.namaKampus, 'Poliwangi');
    },
  );
}
