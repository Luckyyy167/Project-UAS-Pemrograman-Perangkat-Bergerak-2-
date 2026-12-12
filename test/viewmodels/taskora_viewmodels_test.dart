import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mahasiswa_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/mata_kuliah_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/pengingat_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('ViewModel Mahasiswa, MataKuliah, Tugas, dan Pengingat terintegrasi dengan SQLite', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_vm_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'vm.db'));
    final mhsVM = MahasiswaViewModel(
      repository: MahasiswaRepository(appDatabase: appDb),
    );
    final mkVM = MataKuliahViewModel(
      repository: MataKuliahRepository(appDatabase: appDb),
    );
    final tugasVM = TugasViewModel(
      repository: TugasRepository(appDatabase: appDb),
    );
    final pengingatVM = PengingatViewModel(
      pengaturanRepository: PengaturanPengingatRepository(appDatabase: appDb),
      tugasRepository: TugasRepository(appDatabase: appDb),
    );

    // 1. Mahasiswa
    await mhsVM.loadProfil();
    expect(mhsVM.sudahLogin, isFalse);

    final simpanOk = await mhsVM.simpanProfil(
      const Mahasiswa(
        nama: 'Mahasiswa Taskora',
        nim: '362355401001',
        namaKampus: 'Politeknik Negeri Banyuwangi',
      ),
    );
    expect(simpanOk, isTrue);
    expect(mhsVM.sudahLogin, isTrue);
    expect(mhsVM.profil!.nama, 'Mahasiswa Taskora');

    // 2. MataKuliah (kosong sebelum input pengguna, lalu tambah dinamis)
    await mkVM.loadMataKuliah();
    expect(mkVM.mataKuliah, isEmpty);
    expect(mkVM.ringkasanMataKuliah, isEmpty);

    final tambahMkOk = await mkVM.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'IF301',
        namaMataKuliah: 'Pemrograman Mobile',
        namaDosen: 'Bu Sari',
        sks: 3,
        semester: 'Semester 5',
      ),
    );
    expect(tambahMkOk, isTrue);
    expect(mkVM.mataKuliah, hasLength(1));

    final mkId = mkVM.mataKuliah.first.id!;

    // 3. Tugas + Filter + Urutan + Statistik
    await tugasVM.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Beta Tugas',
        deskripsi: 'Deskripsi beta',
        tenggat: DateTime.now().add(const Duration(days: 3)),
      ),
    );
    await tugasVM.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Alpha Tugas',
        deskripsi: 'Deskripsi alpha',
        tenggat: DateTime.now().add(const Duration(hours: 10)),
      ),
    );

    expect(tugasVM.ringkasan.total, 2);
    expect(tugasVM.tugasMendekatiTenggat.length, 2);

    await tugasVM.setUrutan(UrutanTugas.judulAsc);
    expect(tugasVM.tugas.map((t) => t.judulTugas), ['Alpha Tugas', 'Beta Tugas']);

    await tugasVM.setSearchKeyword('Beta');
    expect(tugasVM.tugas.length, 1);
    expect(tugasVM.tugas.first.judulTugas, 'Beta Tugas');

    await tugasVM.resetFilter();
    expect(tugasVM.tugas.length, 2);

    // 4. Pengingat
    await pengingatVM.loadPengingat();
    expect(pengingatVM.pengaturan.pengingatAktif, isTrue);
    expect(pengingatVM.data.mendekatiTenggat.length, 1);
    expect(pengingatVM.jumlahBelumDibaca, 1);

    await pengingatVM.tandaiSemuaDibaca();
    expect(pengingatVM.jumlahBelumDibaca, 0);

    await pengingatVM.setPengingatOtomatisAktif(false);
    expect(pengingatVM.pengaturan.pengingatAktif, isFalse);

    await appDb.close();
  });
}
