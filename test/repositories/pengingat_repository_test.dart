import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('Pengaturan pengingat, filter 3 status terpisah, dan data notifikasi berjalan sesuai', () async {
    final tempDir = Directory.systemTemp.createTempSync('taskora_notif_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final appDb = AppDatabase.withPath(p.join(tempDir.path, 'notif.db'));
    final db = await appDb.database;
    await db.delete('tugas');
    await db.delete('mata_kuliah');

    final pengaturanRepo = PengaturanPengingatRepository(appDatabase: appDb);
    final mkRepo = MataKuliahRepository(appDatabase: appDb);
    final tugasRepo = TugasRepository(appDatabase: appDb);

    // 1. Pengaturan pengingat default & toggle
    final awal = await pengaturanRepo.getPengaturan();
    expect(awal.pengingatAktif, isTrue);
    expect(awal.jamSebelum, 24);

    await pengaturanRepo.setPengingatOtomatisAktif(false);
    expect((await pengaturanRepo.getPengaturan()).pengingatAktif, isFalse);
    await pengaturanRepo.setPengingatOtomatisAktif(true);

    // 2. Siapkan tugas untuk 4 kategori notifikasi
    final mkId = await mkRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Perangkat Bergerak',
        namaDosen: 'Bu Sari',
      ),
    );

    final sekarang = DateTime(2026, 12, 10, 12, 0);

    final idTerlewat = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Proyek UAS Flutter',
        deskripsi: 'CRUD SQLite',
        tenggat: DateTime(2026, 12, 8, 23, 59),
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Tugas 3 Normalisasi',
        deskripsi: 'ERD',
        tenggat: DateTime(2026, 12, 11, 10, 0),
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Implementasi Repository',
        deskripsi: 'Unit test',
        tenggat: DateTime(2026, 12, 15, 23, 59),
      ),
    );
    await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Simulasi VLAN',
        deskripsi: 'Cisco',
        tenggat: DateTime(2026, 12, 9, 23, 59),
        selesai: true,
        notifikasiDibaca: true,
      ),
    );

    // 3. Filter belum selesai dengan kecualikanTerlambat = true (tidak termasuk yang terlewat)
    final belumSelesaiAktif = await tugasRepo.cariDanFilterTugas(
      selesai: false,
      kecualikanTerlambat: true,
      sekarang: sekarang,
    );
    expect(belumSelesaiAktif.length, 2);
    expect(
      belumSelesaiAktif.map((t) => t.judulTugas),
      ['Tugas 3 Normalisasi', 'Implementasi Repository'],
    );

    // 4. Data notifikasi terkelompok + belum dibaca
    final notif = await tugasRepo.getDataNotifikasiPengingat(sekarang: sekarang);
    expect(notif.terlewatiTenggat.length, 1);
    expect(notif.mendekatiTenggat.length, 1);
    expect(notif.terjadwal.length, 1);
    expect(notif.selesai.length, 1);
    expect(notif.jumlahBelumDibaca, 2);
    expect(
      await tugasRepo.countNotifikasiBelumDibaca(sekarang: sekarang),
      2,
    );

    // 5. Toggle pengingat per tugas & tandai semua dibaca
    await tugasRepo.setPengingatTugas(idTerlewat, false);
    expect((await tugasRepo.getTugasById(idTerlewat))!.pengingatAktif, isFalse);

    await tugasRepo.tandaiSemuaNotifikasiDibaca(sekarang: sekarang);
    final setelahDibaca =
        await tugasRepo.getDataNotifikasiPengingat(sekarang: sekarang);
    expect(setelahDibaca.jumlahBelumDibaca, 0);
    expect(
      await tugasRepo.countNotifikasiBelumDibaca(sekarang: sekarang),
      0,
    );

    await appDb.close();
  });
}
