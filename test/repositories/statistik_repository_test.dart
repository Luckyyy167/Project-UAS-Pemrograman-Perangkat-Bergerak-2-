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

  test('Query dashboard, rasio persentase, statistik bulanan, ringkasan matkul, dan tugas terdekat', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_stat_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'stat.db'));
    final db = await appDb.database;
    // Bersihkan seed awal agar hasil agregasi murni sesuai data skenario.
    await db.delete('tugas');
    await db.delete('mata_kuliah');

    final mkRepo = MataKuliahRepository(appDatabase: appDb);
    final tugasRepo = TugasRepository(appDatabase: appDb);

    final mkMobile = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Perangkat Bergerak',
        namaDosen: 'Bu Sari',
        sks: 3,
        semester: 'Ganjil 2026',
      ),
    );
    final mkBasisData = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF202',
        namaMataKuliah: 'Basis Data',
        namaDosen: 'Pak Andi',
        sks: 3,
        semester: 'Ganjil 2026',
      ),
    );
    await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF308',
        namaMataKuliah: 'Kecerdasan Buatan',
        namaDosen: 'Bu Maya',
        sks: 2,
        semester: 'Ganjil 2026',
      ),
    );

    final sekarang = DateTime(2026, 12, 10, 12, 0);

    // 4 tugas: 2 selesai, 1 belum terlambat, 1 terlambat -> 50% selesai, 25% belum, 25% terlambat
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkMobile,
        judulTugas: 'Proyek UAS Flutter',
        deskripsi: 'CRUD SQLite',
        tenggat: DateTime(2026, 12, 8, 23, 59),
        selesai: false,
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkMobile,
        judulTugas: 'Layout Beranda',
        deskripsi: 'UI selesai',
        tenggat: DateTime(2026, 11, 20, 23, 59),
        selesai: true,
        selesaiPada: DateTime(2026, 11, 19, 10, 0),
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkBasisData,
        judulTugas: 'Normalisasi & ERD',
        deskripsi: '3NF',
        tenggat: DateTime(2026, 12, 11, 23, 59),
        selesai: false,
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkBasisData,
        judulTugas: 'Query Agregasi',
        deskripsi: 'GROUP BY',
        tenggat: DateTime(2026, 12, 5, 23, 59),
        selesai: true,
        selesaiPada: DateTime(2026, 12, 4, 15, 0),
      ),
    );

    // 1. Ringkasan tugas & persentase
    final ringkasan = await tugasRepo.getRingkasanTugas(sekarang: sekarang);
    expect(ringkasan.total, 4);
    expect(ringkasan.selesai, 2);
    expect(ringkasan.belumSelesai, 2);
    expect(ringkasan.terlambat, 1);
    expect(ringkasan.belumTerlambat, 1);
    expect(ringkasan.persentaseSelesai, 50.0);
    expect(ringkasan.persentaseBelum, 25.0);
    expect(ringkasan.persentaseTerlambat, 25.0);
    expect(ringkasan.persenSelesaiBulat, 50);

    expect(await tugasRepo.getTotalTugas(), 4);
    expect(await tugasRepo.getJumlahTugasSelesai(), 2);
    expect(await tugasRepo.getJumlahTugasBelumSelesai(), 2);
    expect(
      await tugasRepo.getJumlahTugasBelumSelesai(
        kecualikanTerlambat: true,
        sekarang: sekarang,
      ),
      1,
    );
    expect(await tugasRepo.getJumlahTugasTerlewat(sekarang: sekarang), 1);

    // 2. Statistik bulanan 6 bulan (Jul - Des 2026)
    final bulanan = await tugasRepo.getStatistikBulanan(
      jumlahBulan: 6,
      sekarang: sekarang,
    );
    expect(bulanan.length, 6);
    expect(bulanan.first.periode, '2026-07');
    expect(bulanan.last.periode, '2026-12');
    expect(bulanan[4].periode, '2026-11');
    expect(bulanan[4].total, 1);
    expect(bulanan[4].selesai, 1);
    expect(bulanan[5].total, 3);
    expect(bulanan[5].selesai, 1);
    expect(bulanan[5].terlambat, 1);

    // 3. Ringkasan per mata kuliah (termasuk mata kuliah tanpa tugas)
    final perMatkul = await tugasRepo.getRingkasanPerMataKuliah(
      sekarang: sekarang,
    );
    expect(perMatkul.length, 3);

    final ringkasanBasisData = perMatkul.firstWhere(
      (r) => r.mataKuliah.kodeMataKuliah == 'TIF202',
    );
    expect(ringkasanBasisData.totalTugas, 2);
    expect(ringkasanBasisData.selesai, 1);
    expect(ringkasanBasisData.belumTerlambat, 1);
    expect(ringkasanBasisData.terlambat, 0);
    expect(ringkasanBasisData.persentaseSelesai, 50.0);

    final ringkasanAI = perMatkul.firstWhere(
      (r) => r.mataKuliah.kodeMataKuliah == 'TIF308',
    );
    expect(ringkasanAI.totalTugas, 0);
    expect(ringkasanAI.persentaseSelesai, 0.0);

    // 4. Tugas mendekati tenggat (urgent)
    final urgentSemua = await tugasRepo.getTugasMendekatiTenggat(
      limit: 5,
      sekarang: sekarang,
    );
    expect(urgentSemua.length, 2);
    expect(urgentSemua.first.judulTugas, 'Proyek UAS Flutter');
    expect(urgentSemua.last.judulTugas, 'Normalisasi & ERD');

    final hanyaMendatang = await tugasRepo.getTugasMendekatiTenggat(
      limit: 5,
      rentang: const Duration(days: 2),
      sertakanTerlambat: false,
      sekarang: sekarang,
    );
    expect(hanyaMendatang.length, 1);
    expect(hanyaMendatang.first.judulTugas, 'Normalisasi & ERD');

    await appDb.close();
  });

  test('Statistik menangani database kosong tanpa NaN dan berubah dinamis saat CRUD tugas', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_stat_dyn_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'stat_dyn.db'));
    addTearDown(appDb.close);

    final db = await appDb.database;
    await db.delete('tugas');
    await db.delete('mata_kuliah');

    final mkRepo = MataKuliahRepository(appDatabase: appDb);
    final tugasRepo = TugasRepository(appDatabase: appDb);
    final sekarang = DateTime(2026, 12, 10, 12, 0);

    // 1. Kondisi database kosong (tidak boleh division by zero / NaN).
    final kosong = await tugasRepo.getRingkasanTugas(sekarang: sekarang);
    expect(kosong.total, 0);
    expect(kosong.selesai, 0);
    expect(kosong.belumSelesai, 0);
    expect(kosong.terlambat, 0);
    expect(kosong.persentaseSelesai, 0.0);
    expect(kosong.persentaseSelesai.isNaN, isFalse);
    expect(await tugasRepo.getTugasMendekatiTenggat(sekarang: sekarang), isEmpty);
    expect(
      await tugasRepo.getRingkasanPerMataKuliah(sekarang: sekarang),
      isEmpty,
    );

    final bulananKosong = await tugasRepo.getStatistikBulanan(
      jumlahBulan: 6,
      sekarang: sekarang,
    );
    expect(bulananKosong.length, 6);
    expect(bulananKosong.every((b) => b.total == 0), isTrue);

    // 2. Perubahan statistik saat tugas ditambah, diubah statusnya, lalu dihapus.
    final mkId = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'IF301',
        namaMataKuliah: 'Rekayasa Perangkat Lunak',
        namaDosen: 'Pak Budi',
      ),
    );
    final t1 = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'SRS Dokumen',
        deskripsi: 'Bab 1-3',
        tenggat: DateTime(2026, 12, 12, 23, 59),
        selesai: false,
      ),
    );

    final setelahTambah = await tugasRepo.getRingkasanTugas(sekarang: sekarang);
    expect(setelahTambah.total, 1);
    expect(setelahTambah.selesai, 0);
    expect(setelahTambah.persentaseSelesai, 0.0);

    await tugasRepo.ubahStatusTugas(t1, true, waktuSelesai: sekarang);
    final setelahSelesai = await tugasRepo.getRingkasanTugas(sekarang: sekarang);
    expect(setelahSelesai.total, 1);
    expect(setelahSelesai.selesai, 1);
    expect(setelahSelesai.persentaseSelesai, 100.0);

    await tugasRepo.hapusTugas(t1);
    final setelahHapus = await tugasRepo.getRingkasanTugas(sekarang: sekarang);
    expect(setelahHapus.total, 0);
    expect(setelahHapus.persentaseSelesai, 0.0);
  });
}
