import 'package:project_uas_kelompok_2/views/widgets/liquid_glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/auth/screens/login_screen.dart';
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
}

void main() {
  setUpAll(() {
    AmbientGlassBackground.enableLoop = false;
  });
  testWidgets('LoginScreen memvalidasi form dan menyimpan profil mahasiswa', (
    tester,
  ) async {
    final vm = MahasiswaViewModel(repository: _FakeMahasiswaRepository());
    var loginBerhasil = false;

    await tester.pumpWidget(
      ChangeNotifierProvider<MahasiswaViewModel>.value(
        value: vm,
        child: MaterialApp(
          theme: AppTheme.light,
          home: LoginScreen(
            onLoginSuccess: () => loginBerhasil = true,
          ),
        ),
      ),
    );

    expect(find.text('Taskora'), findsWidgets);
    expect(find.text('Ayo mulai'), findsOneWidget);

    // Submit form kosong -> tampilkan pesan validasi.
    await tester.ensureVisible(find.text('Ayo mulai'));
    await tester.tap(find.text('Ayo mulai'));
    await tester.pumpAndSettle();

    expect(find.text('Nama mahasiswa tidak boleh kosong.'), findsOneWidget);
    expect(find.text('NIM wajib diisi.'), findsOneWidget);
    expect(find.text('Nama kampus wajib diisi.'), findsOneWidget);
    expect(loginBerhasil, isFalse);

    // Isi seluruh field dengan valid.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Lucky Dwi Darmawan');
    await tester.enterText(fields.at(1), '362558302010');
    await tester.enterText(fields.at(2), 'Politeknik Negeri Banyuwangi');

    await tester.ensureVisible(find.text('Ayo mulai'));
    await tester.tap(find.text('Ayo mulai'));
    await tester.pumpAndSettle();

    expect(loginBerhasil, isTrue);
    expect(vm.sudahLogin, isTrue);
    expect(vm.profil?.nama, 'Lucky Dwi Darmawan');
    expect(vm.profil?.nim, '362558302010');
    expect(vm.profil?.namaKampus, 'Politeknik Negeri Banyuwangi');
  });
}
