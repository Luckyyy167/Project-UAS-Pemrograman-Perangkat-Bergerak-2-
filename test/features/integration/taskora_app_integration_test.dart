import 'package:project_uas_kelompok_2/views/widgets/liquid_glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/widgets/taskora_bottom_navigation.dart';
import 'package:project_uas_kelompok_2/main.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/pengaturan_pengingat.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';

class _FakeMahasiswaRepo extends MahasiswaRepository {
  Mahasiswa? _profil;
  _FakeMahasiswaRepo([this._profil]);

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
    _profil = mahasiswa;
    return 1;
  }
}

class _FakeMataKuliahRepo extends MataKuliahRepository {
  final List<MataKuliah> _courses;
  final List<Tugas> _tasks;

  _FakeMataKuliahRepo(this._courses, this._tasks);

  @override
  Future<List<MataKuliah>> getAllMataKuliah() async => List.of(_courses);

  @override
  Future<int> tambahMataKuliah(MataKuliah data) async {
    _courses.add(data.copyWith(id: _courses.length + 1));
    return _courses.length;
  }

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanMataKuliah({
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    return _courses.map((mk) {
      final tMk = _tasks.where((t) => t.mataKuliahId == mk.id).toList();
      final selesai = tMk.where((t) => t.selesai).length;
      final terlambat = tMk.where((t) => t.isTerlambat(now)).length;
      return RingkasanMataKuliah(
        mataKuliah: mk,
        totalTugas: tMk.length,
        selesai: selesai,
        belumSelesai: tMk.length - selesai,
        belumTerlambat: tMk.length - selesai - terlambat,
        terlambat: terlambat,
      );
    }).toList();
  }
}

class _FakePengaturanRepo extends PengaturanPengingatRepository {
  PengaturanPengingat _pengaturan = const PengaturanPengingat(
    id: 1,
    pengingatAktif: true,
    jamSebelum: 24,
  );

  @override
  Future<PengaturanPengingat> getPengaturan() async => _pengaturan;

  @override
  Future<int> setPengingatOtomatisAktif(
    bool aktif, {
    DateTime? waktuSekarang,
  }) async {
    _pengaturan = _pengaturan.copyWith(pengingatAktif: aktif);
    return 1;
  }
}

class _FakeTugasRepo extends TugasRepository {
  final List<Tugas> _items;
  final _FakePengaturanRepo _pengaturanRepo;

  _FakeTugasRepo(this._items, this._pengaturanRepo);

  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async {
    return _items.where((t) {
      if (mataKuliahId != null && t.mataKuliahId != mataKuliahId) return false;
      return true;
    }).toList();
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    final total = _items.length;
    final selesai = _items.where((t) => t.selesai).length;
    final terlambat = _items.where((t) => t.isTerlambat(now)).length;
    return TugasRingkasan(
      total: total,
      selesai: selesai,
      belumSelesai: total - selesai,
      terlambat: terlambat,
    );
  }

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    DateTime? sekarang,
    bool sertakanTerlambat = true,
  }) async {
    return _items.where((t) => !t.selesai).take(limit).toList();
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    return [
      StatistikBulananTugas(
        tahun: now.year,
        bulan: now.month,
        periode: '${now.year}-${now.month.toString().padLeft(2, '0')}',
        total: _items.length,
        selesai: _items.where((t) => t.selesai).length,
        belumSelesai: _items.where((t) => !t.selesai).length,
        terlambat: _items.where((t) => t.isTerlambat(now)).length,
      ),
    ];
  }

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async =>
      const [];

  @override
  Future<DataNotifikasiPengingat> getDataNotifikasiPengingat({
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    final pengaturan = await _pengaturanRepo.getPengaturan();
    return DataNotifikasiPengingat(
      pengaturan: pengaturan,
      terlewatiTenggat:
          _items.where((t) => t.isTerlambat(now)).toList(),
      mendekatiTenggat: const [],
      terjadwal:
          _items.where((t) => !t.selesai && !t.isTerlambat(now)).toList(),
      selesai: _items.where((t) => t.selesai).toList(),
    );
  }
}

void main() {
  setUpAll(() {
    AmbientGlassBackground.enableLoop = false;
  });
  testWidgets(
    'Alur integrasi TaskoraApp dari Login ke seluruh tab dan Notifikasi pada 393x852',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime.now();
      final courses = [
        const MataKuliah(
          id: 1,
          namaMataKuliah: 'Pemrograman Mobile',
          kodeMataKuliah: 'IF301',
          namaDosen: 'Dosen Mobile',
          sks: 3,
          semester: '5',
        ),
      ];
      final tasks = [
        Tugas(
          id: 1,
          mataKuliahId: 1,
          namaMataKuliah: 'Pemrograman Mobile',
          kodeMataKuliah: 'IF301',
          judulTugas: 'Integrasi UI Taskora',
          deskripsi: 'Integrasi navigasi dan tampilan.',
          tenggat: now.add(const Duration(days: 2)),
          selesai: false,
        ),
      ];
      final pengaturanRepo = _FakePengaturanRepo();

      await tester.pumpWidget(
        TaskoraApp(
          mahasiswaRepository: _FakeMahasiswaRepo(),
          mataKuliahRepository: _FakeMataKuliahRepo(courses, tasks),
          tugasRepository: _FakeTugasRepo(tasks, pengaturanRepo),
          pengaturanPengingatRepository: pengaturanRepo,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Masuk melalui LoginScreen
      expect(find.text('Ayo mulai'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Lucky Dwi Darmawan',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '230102001');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Universitas Taskora',
      );
      await tester.tap(find.text('Ayo mulai'));
      await tester.pumpAndSettle();

      // 2. Beranda tampil dengan nama mahasiswa dan daftar tugas urgent
      expect(find.textContaining('Lucky'), findsWidgets);
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('Integrasi UI Taskora'), findsWidgets);
      await tester.drag(find.byType(ListView).first, const Offset(0, 250));
      await tester.pumpAndSettle();

      // 3. Buka Notifikasi Pengingat lalu kembali
      await tester.tap(find.byIcon(Icons.notifications_none_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi Pengingat'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 4. Berpindah ke tab Tugas, Mata Kuliah, Statistik, dan Profil
      await tester.tap(
        find.descendant(
          of: find.byType(TaskoraBottomNavigation),
          matching: find.text('Tugas'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Daftar Tugas'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(TaskoraBottomNavigation),
          matching: find.text('Mata Kuliah'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pemrograman Mobile'), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(TaskoraBottomNavigation),
          matching: find.text('Statistik'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan & Statistik'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(TaskoraBottomNavigation),
          matching: find.text('Profil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan Profil'), findsOneWidget);
      expect(find.text('Lucky Dwi Darmawan'), findsOneWidget);
    },
  );

  testWidgets(
    'Seluruh tab TaskoraShell bebas RenderFlex overflow pada layar sempit 320x568',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final pengaturanRepo = _FakePengaturanRepo();
      final courses = [
        const MataKuliah(
          id: 1,
          namaMataKuliah: 'Basis Data Lanjut',
          kodeMataKuliah: 'IF204',
          namaDosen: 'Dosen Basis Data',
          sks: 3,
          semester: '4',
        ),
      ];
      final tasks = [
        Tugas(
          id: 1,
          mataKuliahId: 1,
          namaMataKuliah: 'Basis Data Lanjut',
          kodeMataKuliah: 'IF204',
          judulTugas: 'Normalisasi Skema SQLite',
          deskripsi: 'Audit skema database.',
          tenggat: DateTime.now().add(const Duration(days: 1)),
          selesai: false,
        ),
      ];

      await tester.pumpWidget(
        TaskoraApp(
          mahasiswaRepository: _FakeMahasiswaRepo(
            const Mahasiswa(
              id: 1,
              nama: 'Lucky Dwi Darmawan',
              nim: '230102001',
              namaKampus: 'Universitas Taskora',
            ),
          ),
          mataKuliahRepository: _FakeMataKuliahRepo(courses, tasks),
          tugasRepository: _FakeTugasRepo(tasks, pengaturanRepo),
          pengaturanPengingatRepository: pengaturanRepo,
        ),
      );
      await tester.pumpAndSettle();

      for (final label in ['Tugas', 'Mata Kuliah', 'Statistik', 'Profil', 'Beranda']) {
        await tester.tap(
          find.descendant(
            of: find.byType(TaskoraBottomNavigation),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
      }
    },
  );
}
