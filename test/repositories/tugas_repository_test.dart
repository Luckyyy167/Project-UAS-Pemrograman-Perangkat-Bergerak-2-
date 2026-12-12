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

  late Directory tempDir;
  late AppDatabase appDb;
  late MataKuliahRepository mataKuliahRepo;
  late TugasRepository tugasRepo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('taskora_tugas_repo_');
    appDb = AppDatabase.withPath(p.join(tempDir.path, 'tugas_repo.db'));
    mataKuliahRepo = MataKuliahRepository(appDatabase: appDb);
    tugasRepo = TugasRepository(appDatabase: appDb);

    final db = await appDb.database;
    await db.delete('tugas');
    await db.delete('mata_kuliah');
  });

  tearDown(() async {
    await appDb.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'getAllTugasWithMataKuliah mengambil nama dan kode mata kuliah',
    () async {
      final mkId = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      );

      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Normalisasi',
          deskripsi: 'Bentuk 3NF',
          tenggat: DateTime(2026, 12, 15, 20, 0),
        ),
      );

      final hasil = await tugasRepo.getAllTugasWithMataKuliah();

      expect(hasil.length, 1);
      expect(hasil.first.namaMataKuliah, 'Basis Data');
      expect(hasil.first.kodeMataKuliah, 'IF101');
    },
  );

  test(
    'cariDanFilterTugas memfilter keyword, mata kuliah, status, dan overdue',
    () async {
      final mkBasisData = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      );
      final mkMobile = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF202',
          namaMataKuliah: 'Pemrograman Bergerak',
          namaDosen: 'Bu Sari',
        ),
      );

      final sekarang = DateTime(2026, 12, 9, 12, 0);

      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkBasisData,
          judulTugas: 'ERD Toko',
          deskripsi: 'Relasi tabel',
          tenggat: DateTime(2026, 12, 8, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkMobile,
          judulTugas: 'Layout Flutter',
          deskripsi: 'Halaman beranda',
          tenggat: DateTime(2026, 12, 11, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkMobile,
          judulTugas: 'Setup Repo',
          deskripsi: 'Init project',
          tenggat: DateTime(2026, 12, 7, 12, 0),
          selesai: true,
        ),
      );

      final cariMatkul = await tugasRepo.cariDanFilterTugas(
        keyword: 'bergerak',
      );
      expect(cariMatkul.length, 2);

      final filterMk = await tugasRepo.cariDanFilterTugas(
        mataKuliahId: mkBasisData,
      );
      expect(filterMk.length, 1);
      expect(filterMk.first.judulTugas, 'ERD Toko');

      final filterSelesai = await tugasRepo.cariDanFilterTugas(selesai: true);
      expect(filterSelesai.length, 1);
      expect(filterSelesai.first.judulTugas, 'Setup Repo');

      final filterOverdue = await tugasRepo.cariDanFilterTugas(
        hanyaTerlambat: true,
        sekarang: sekarang,
      );
      expect(filterOverdue.length, 1);
      expect(filterOverdue.first.judulTugas, 'ERD Toko');
    },
  );

  test(
    'getRingkasanTugas menghitung total, selesai, belum selesai, dan terlambat',
    () async {
      final mkId = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      );

      final sekarang = DateTime(2026, 12, 9, 12, 0);

      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Tugas 1',
          deskripsi: 'Lewat dan belum selesai',
          tenggat: DateTime(2026, 12, 8, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Tugas 2',
          deskripsi: 'Belum lewat',
          tenggat: DateTime(2026, 12, 12, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mkId,
          judulTugas: 'Tugas 3',
          deskripsi: 'Sudah selesai',
          tenggat: DateTime(2026, 12, 7, 12, 0),
          selesai: true,
        ),
      );

      final ringkasan = await tugasRepo.getRingkasanTugas(sekarang: sekarang);

      expect(ringkasan.total, 3);
      expect(ringkasan.selesai, 1);
      expect(ringkasan.belumSelesai, 2);
      expect(ringkasan.terlambat, 1);
    },
  );

  test('getTugasById, ubahTugas, ubahStatusTugas, dan pengurutan cariDanFilterTugas berjalan sesuai', () async {
    final mkId = await mataKuliahRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Perangkat Bergerak',
        namaDosen: 'Bu Sari',
        sks: 3,
        semester: 'Ganjil 2026',
      ),
    );

    final idA = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Zeta Tugas',
        deskripsi: 'Akhir',
        tenggat: DateTime(2026, 12, 20, 23, 59),
      ),
    );
    final idB = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Alpha Tugas',
        deskripsi: 'Awal',
        tenggat: DateTime(2026, 12, 12, 23, 59),
      ),
    );

    final detail = await tugasRepo.getTugasById(idA);
    expect(detail, isNotNull);
    expect(detail!.namaMataKuliah, 'Pemrograman Perangkat Bergerak');
    expect(detail.kodeMataKuliah, 'TIF304');

    // Pencarian berdasarkan kode mata kuliah.
    final cariKode = await tugasRepo.cariDanFilterTugas(keyword: 'TIF304');
    expect(cariKode.length, 2);

    // Pengurutan tenggat terdekat & terjauh.
    final terdekat = await tugasRepo.cariDanFilterTugas(
      urutan: UrutanTugas.tenggatTerdekat,
    );
    expect(terdekat.map((t) => t.id), [idB, idA]);

    final terjauh = await tugasRepo.cariDanFilterTugas(
      urutan: UrutanTugas.tenggatTerjauh,
    );
    expect(terjauh.map((t) => t.id), [idA, idB]);

    final judulAsc = await tugasRepo.cariDanFilterTugas(
      urutan: UrutanTugas.judulAsc,
    );
    expect(judulAsc.map((t) => t.judulTugas), ['Alpha Tugas', 'Zeta Tugas']);

    // Ubah status ke selesai mengisi selesaiPada; kembalikan ke belum selesai menghapus selesaiPada.
    final waktuSelesai = DateTime(2026, 12, 10, 15, 0);
    await tugasRepo.ubahStatusTugas(idB, true, waktuSelesai: waktuSelesai);
    final selesai = await tugasRepo.getTugasById(idB);
    expect(selesai!.selesai, isTrue);
    expect(selesai.selesaiPada, waktuSelesai);
    expect(selesai.notifikasiDibaca, isTrue);

    await tugasRepo.ubahTugas(selesai.copyWith(judulTugas: 'Alpha Revisi'));
    expect((await tugasRepo.getTugasById(idB))!.judulTugas, 'Alpha Revisi');

    await tugasRepo.ubahStatusTugas(idB, false);
    final belum = await tugasRepo.getTugasById(idB);
    expect(belum!.selesai, isFalse);
    expect(belum.selesaiPada, isNull);
  });

  test('getAllTugas, ubahTugas penuh, dan hapusTugas bekerja per ID tanpa duplikasi', () async {
    final mkId = await mataKuliahRepo.tambahMataKuliah(
      const MataKuliah(
        kodeMataKuliah: 'TIF304',
        namaMataKuliah: 'Pemrograman Perangkat Bergerak',
        namaDosen: 'Bu Sari',
      ),
    );

    final idA = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: '  Tugas A  ',
        deskripsi: '  Deskripsi A  ',
        tenggat: DateTime(2026, 12, 20, 23, 59),
      ),
    );
    final idB = await tugasRepo.tambahTugas(
      Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Tugas B',
        deskripsi: 'Deskripsi B',
        tenggat: DateTime(2026, 12, 12, 23, 59),
      ),
    );

    final semua = await tugasRepo.getAllTugas();
    expect(semua, hasLength(2));
    expect(semua.map((tugas) => tugas.id), [idB, idA]);
    expect(semua.last.judulTugas, 'Tugas A');
    expect(semua.last.deskripsi, 'Deskripsi A');
    expect(semua.last.selesai, isFalse);
    expect(semua.last.pengingatAktif, isTrue);
    expect(semua.last.notifikasiDibaca, isFalse);

    final detailA = await tugasRepo.getTugasById(idA);
    expect(detailA, isNotNull);
    expect(detailA!.namaMataKuliah, 'Pemrograman Perangkat Bergerak');
    expect(detailA.kodeMataKuliah, 'TIF304');

    await tugasRepo.ubahTugas(
      detailA.copyWith(
        judulTugas: '  Tugas A Revisi  ',
        deskripsi: '  Deskripsi Revisi  ',
        tenggat: DateTime(2026, 12, 25, 10, 30),
        pengingatAktif: false,
        notifikasiDibaca: true,
      ),
    );

    final setelahUbah = await tugasRepo.getTugasById(idA);
    expect(setelahUbah, isNotNull);
    expect(setelahUbah!.judulTugas, 'Tugas A Revisi');
    expect(setelahUbah.deskripsi, 'Deskripsi Revisi');
    expect(setelahUbah.tenggat, DateTime(2026, 12, 25, 10, 30));
    expect(setelahUbah.pengingatAktif, isFalse);
    expect(setelahUbah.notifikasiDibaca, isTrue);
    expect(setelahUbah.selesai, isFalse);
    expect(await tugasRepo.getAllTugas(), hasLength(2));

    await tugasRepo.hapusTugas(idA);
    expect(await tugasRepo.getTugasById(idA), isNull);
    expect(await tugasRepo.getTugasById(idB), isNotNull);
    final tersisa = await tugasRepo.getAllTugas();
    expect(tersisa, hasLength(1));
    expect(tersisa.single.id, idB);
  });

  test(
    'tambah dan ubah tugas menolak judul kosong atau mata kuliah tidak valid',
    () async {
      final mkId = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'TIF304',
          namaMataKuliah: 'Pemrograman Perangkat Bergerak',
          namaDosen: 'Bu Sari',
        ),
      );

      final tugasValid = Tugas(
        mataKuliahId: mkId,
        judulTugas: 'Tugas Valid',
        deskripsi: '',
        tenggat: DateTime(2026, 12, 20, 23, 59),
      );

      await expectLater(
        () => tugasRepo.tambahTugas(tugasValid.copyWith(judulTugas: '   ')),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => tugasRepo.tambahTugas(tugasValid.copyWith(mataKuliahId: 0)),
        throwsA(isA<ArgumentError>()),
      );
      expect(await tugasRepo.getAllTugas(), isEmpty);

      final id = await tugasRepo.tambahTugas(tugasValid);
      final tugas = await tugasRepo.getTugasById(id);
      expect(tugas, isNotNull);
      expect(tugas!.deskripsi, '');

      await expectLater(
        () => tugasRepo.ubahTugas(tugas.copyWith(judulTugas: '   ')),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => tugasRepo.ubahTugas(tugas.copyWith(mataKuliahId: -1)),
        throwsA(isA<ArgumentError>()),
      );

      final setelahUbah = await tugasRepo.getTugasById(id);
      expect(setelahUbah!.judulTugas, 'Tugas Valid');
      expect(setelahUbah.mataKuliahId, mkId);
      expect(setelahUbah.deskripsi, '');
    },
  );

  test(
    'Pencarian nama tugas, kombinasi filter, pengurutan tenggatTerjauh, hasil kosong, dan read-only',
    () async {
      final mk1 = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Pak Andi',
        ),
      );
      final mk2 = await mataKuliahRepo.tambahMataKuliah(
        const MataKuliah(
          kodeMataKuliah: 'IF202',
          namaMataKuliah: 'Pemrograman Bergerak',
          namaDosen: 'Bu Sari',
        ),
      );

      final sekarang = DateTime(2026, 12, 9, 12, 0);

      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mk1,
          judulTugas: 'Laporan SQLite',
          deskripsi: 'Tahap 1',
          tenggat: DateTime(2026, 12, 10, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mk1,
          judulTugas: 'Laporan ERD',
          deskripsi: 'Sudah lewat',
          tenggat: DateTime(2026, 12, 7, 12, 0),
          selesai: false,
        ),
      );
      await tugasRepo.tambahTugas(
        Tugas(
          mataKuliahId: mk2,
          judulTugas: 'Laporan Flutter',
          deskripsi: 'Selesai',
          tenggat: DateTime(2026, 12, 15, 12, 0),
          selesai: true,
        ),
      );

      final jumlahAwal = (await tugasRepo.getAllTugas()).length;

      // Pencarian berdasarkan nama tugas + kombinasi filter mata kuliah & belum selesai non-overdue.
      final kombinasi = await tugasRepo.cariDanFilterTugas(
        keyword: 'Laporan',
        mataKuliahId: mk1,
        selesai: false,
        kecualikanTerlambat: true,
        sekarang: sekarang,
      );
      expect(kombinasi.length, 1);
      expect(kombinasi.first.judulTugas, 'Laporan SQLite');

      // Pengurutan tenggat terjauh (tugas belum selesai diprioritaskan di atas tugas selesai).
      final urutTerjauh = await tugasRepo.cariDanFilterTugas(
        urutan: UrutanTugas.tenggatTerjauh,
      );
      expect(urutTerjauh.first.judulTugas, 'Laporan SQLite');
      expect(urutTerjauh[1].judulTugas, 'Laporan ERD');
      expect(urutTerjauh.last.judulTugas, 'Laporan Flutter');

      // Hasil pencarian kosong.
      final kosong = await tugasRepo.cariDanFilterTugas(
        keyword: 'kata-kunci-tidak-ditemukan',
      );
      expect(kosong, isEmpty);

      // Pastikan operasi pencarian & filter tidak mengubah jumlah baris di SQLite.
      expect((await tugasRepo.getAllTugas()).length, jumlahAwal);
    },
  );
}
