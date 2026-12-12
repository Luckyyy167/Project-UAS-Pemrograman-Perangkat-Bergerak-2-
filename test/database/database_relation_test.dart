import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'Relasi foreign key, perubahan relasi, proteksi hapus, cascade, dan bebas orphan records',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('taskora_relasi_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final appDb = AppDatabase.withPath(p.join(tempDir.path, 'relasi.db'));
      addTearDown(appDb.close);

      final db = await appDb.database;
      await db.delete('tugas');
      await db.delete('mata_kuliah');

      // 1. Pastikan PRAGMA foreign_keys aktif.
      final fkPragma = await db.rawQuery('PRAGMA foreign_keys');
      expect(fkPragma.first['foreign_keys'], 1);

      final mkRepo = MataKuliahRepository(appDatabase: appDb);
      final tugasRepo = TugasRepository(appDatabase: appDb);

      final mkBasisDataId = await mkRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      );
      final mkMobileId = await mkRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF202',
          namaMataKuliah: 'Pemrograman Mobile',
          namaDosen: 'Bu Sari',
        ),
      );

      // 2. Insert tugas dengan mata_kuliah_id tidak valid harus ditolak FK.
      await expectLater(
        () => tugasRepo.tambahTugas(
          Tugas(
            mataKuliahId: 9999,
            judulTugas: 'Tugas Invalid FK',
            deskripsi: 'Seharusnya gagal',
            tenggat: DateTime(2026, 12, 20, 23, 59),
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );

      // 3. Insert tugas valid dan cek pengambilan berdasarkan mata kuliah.
      final tugasId = await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkBasisDataId,
          judulTugas: 'Normalisasi 3NF',
          deskripsi: 'Relasi antar tabel',
          tenggat: DateTime(2026, 12, 21, 23, 59),
        ),
      );

      expect((await tugasRepo.getTugasByMataKuliah(mkBasisDataId)).length, 1);
      expect(await tugasRepo.getTugasByMataKuliah(mkMobileId), isEmpty);

      // 4. Ubah relasi tugas ke mata kuliah lain yang valid.
      final tugasAwal = await tugasRepo.getTugasById(tugasId);
      expect(tugasAwal, isNotNull);
      await tugasRepo.ubahTugas(tugasAwal!.copyWith(mataKuliahId: mkMobileId));

      expect(await tugasRepo.getTugasByMataKuliah(mkBasisDataId), isEmpty);
      final tugasMobile = await tugasRepo.getTugasByMataKuliah(mkMobileId);
      expect(tugasMobile.length, 1);
      expect(tugasMobile.first.namaMataKuliah, 'Pemrograman Mobile');

      // Mengubah relasi ke ID mata kuliah tidak valid harus ditolak FK.
      await expectLater(
        () => tugasRepo.ubahTugas(tugasAwal.copyWith(mataKuliahId: 8888)),
        throwsA(isA<DatabaseException>()),
      );

      // 5. Hapus mata kuliah yang masih punya tugas tanpa hapusTugasTerkait ditolak.
      await expectLater(
        () => mkRepo.hapusMataKuliah(mkMobileId),
        throwsA(isA<StateError>()),
      );
      expect(await mkRepo.getMataKuliahById(mkMobileId), isNotNull);

      // 6. Hapus dengan hapusTugasTerkait = true membersihkan keduanya tanpa orphan.
      await mkRepo.hapusMataKuliah(mkMobileId, hapusTugasTerkait: true);
      expect(await mkRepo.getMataKuliahById(mkMobileId), isNull);
      expect(await tugasRepo.getTugasById(tugasId), isNull);

      // 7. Uji aturan foreign key RESTRICT langsung pada level SQLite.
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkBasisDataId,
          judulTugas: 'Uji Restrict FK',
          deskripsi: 'Menahan hapus mata kuliah langsung di SQLite',
          tenggat: DateTime(2026, 12, 22, 23, 59),
        ),
      );
      await expectLater(
        () => db.delete(
          'mata_kuliah',
          where: 'id = ?',
          whereArgs: [mkBasisDataId],
        ),
        throwsA(isA<DatabaseException>()),
      );
      await mkRepo.hapusMataKuliah(mkBasisDataId, hapusTugasTerkait: true);
      expect(await tugasRepo.getAllTugas(), isEmpty);

      // 8. Pastikan tidak ada pelanggaran foreign key / orphan records.
      final fkCheck = await db.rawQuery('PRAGMA foreign_key_check');
      expect(fkCheck, isEmpty);
    },
  );
}
