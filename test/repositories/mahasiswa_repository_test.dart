import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'CRUD profil mahasiswa menyimpan, membaca, dan memperbarui tanpa akun baru',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_mhs_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final appDb = AppDatabase.withPath(p.join(tempDir.path, 'mhs.db'));
      final repo = MahasiswaRepository(appDatabase: appDb);

      expect(await repo.sudahLogin(), isFalse);
      expect(await repo.getProfilMahasiswa(), isNull);

      final idPertama = await repo.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: '  Mahasiswa  ',
          nim: '362355401001',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
      );
      expect(idPertama, 1);
      expect(await repo.sudahLogin(), isTrue);

      final profil = await repo.getProfilMahasiswa();
      expect(profil, isNotNull);
      expect(profil!.nama, 'Mahasiswa');
      expect(profil.nim, '362355401001');

      // Simpan ulang memperbarui profil yang sama tanpa menambah baris baru.
      final idKedua = await repo.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '362558302010',
          namaKampus: 'Poliwangi',
        ),
      );
      expect(idKedua, idPertama);

      final db = await appDb.database;
      final rows = await db.query('mahasiswa');
      expect(rows.length, 1);

      await repo.ubahProfilMahasiswa(
        profil.copyWith(
          nama: 'Lucky D.',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
      );
      final setelahUbah = await repo.getProfilMahasiswa();
      expect(setelahUbah!.nama, 'Lucky D.');
      expect(setelahUbah.namaKampus, 'Politeknik Negeri Banyuwangi');

      await repo.hapusProfilMahasiswa(idPertama);
      expect(await repo.sudahLogin(), isFalse);

      await appDb.close();
    },
  );

  test(
    'simpan dan ubah profil menolak data wajib kosong tanpa mengubah data lama',
    () async {
      final tempDir = Directory.systemTemp.createTempSync(
        'taskora_mhs_validasi_',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final appDb = AppDatabase.withPath(
        p.join(tempDir.path, 'mhs_validasi.db'),
      );
      addTearDown(appDb.close);
      final repo = MahasiswaRepository(appDatabase: appDb);

      final dataTidakValid = [
        const Mahasiswa(
          nama: '   ',
          nim: '362355401001',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '   ',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: 'ABC12345',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '1234',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '362355401001',
          namaKampus: '   ',
        ),
      ];

      for (final mahasiswa in dataTidakValid) {
        await expectLater(
          () => repo.simpanProfilMahasiswa(mahasiswa),
          throwsA(isA<ArgumentError>()),
        );
      }

      expect(await repo.sudahLogin(), isFalse);
      expect(await repo.getProfilMahasiswa(), isNull);

      final id = await repo.simpanProfilMahasiswa(
        const Mahasiswa(
          nama: 'Lucky Dwi Darmawan',
          nim: '362355401001',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
      );
      final profil = await repo.getProfilMahasiswa();
      expect(profil, isNotNull);
      expect(profil!.id, id);

      await expectLater(
        () => repo.ubahProfilMahasiswa(profil.copyWith(nama: '   ')),
        throwsA(isA<ArgumentError>()),
      );

      final setelahUbah = await repo.getProfilMahasiswa();
      expect(setelahUbah!.nama, 'Lucky Dwi Darmawan');
      expect(setelahUbah.nim, '362355401001');
      expect(setelahUbah.namaKampus, 'Politeknik Negeri Banyuwangi');
    },
  );
}
