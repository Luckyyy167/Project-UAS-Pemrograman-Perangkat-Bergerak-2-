import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/database/app_database.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MataKuliahRepository mataKuliahRepo;
  late TugasRepository tugasRepo;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final path = await databaseFactory.getDatabasesPath();
    await databaseFactory.deleteDatabase('$path/pengelola_tugas.db');

    mataKuliahRepo = MataKuliahRepository();
    tugasRepo = TugasRepository();
  });

  setUp(() async {
    final db = await AppDatabase.instance.database;
    await db.delete('tugas');
    await db.delete('mata_kuliah');
  });

  tearDownAll(() async {
    await (await AppDatabase.instance.database).close();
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

  test(
    'getTugasById, ubahTugas, ubahStatusTugas, dan pengurutan cariDanFilterTugas berjalan sesuai',
    () async {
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
    },
  );
}
