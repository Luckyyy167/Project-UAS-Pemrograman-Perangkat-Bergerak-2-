import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/auth/screens/login_screen.dart';
import 'package:project_uas_kelompok_2/features/courses/screens/daftar_mata_kuliah_screen.dart';
import 'package:project_uas_kelompok_2/features/courses/screens/tambah_mata_kuliah_screen.dart';
import 'package:project_uas_kelompok_2/features/home/screens/beranda_screen.dart';
import 'package:project_uas_kelompok_2/features/profile/screens/pengaturan_profil_screen.dart';
import 'package:project_uas_kelompok_2/features/reminder/screens/notifikasi_pengingat_screen.dart';
import 'package:project_uas_kelompok_2/features/statistics/screens/ringkasan_statistik_screen.dart';
import 'package:project_uas_kelompok_2/features/tasks/screens/daftar_tugas_screen.dart';
import 'package:project_uas_kelompok_2/features/tasks/screens/detail_tugas_screen.dart';
import 'package:project_uas_kelompok_2/features/tasks/screens/tambah_tugas_screen.dart';
import 'package:project_uas_kelompok_2/models/mahasiswa.dart';
import 'package:project_uas_kelompok_2/models/mata_kuliah.dart';
import 'package:project_uas_kelompok_2/models/pengaturan_pengingat.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/mahasiswa_repository.dart';
import 'package:project_uas_kelompok_2/repositories/mata_kuliah_repository.dart';
import 'package:project_uas_kelompok_2/repositories/pengaturan_pengingat_repository.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/mahasiswa_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/mata_kuliah_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/pengingat_viewmodel.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';
import 'package:provider/provider.dart';

class _ScrollMahasiswaRepo extends MahasiswaRepository {
  final Mahasiswa? _profil;
  _ScrollMahasiswaRepo(this._profil);

  @override
  Future<Mahasiswa?> getProfilMahasiswa() async => _profil;
}

class _ScrollMataKuliahRepo extends MataKuliahRepository {
  final List<MataKuliah> courses;
  final List<Tugas> tasks;
  _ScrollMataKuliahRepo(this.courses, this.tasks);

  @override
  Future<List<MataKuliah>> getAllMataKuliah() async => courses;

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanMataKuliah({
    DateTime? sekarang,
  }) async {
    return courses
        .map(
          (mk) => RingkasanMataKuliah(
            mataKuliah: mk,
            totalTugas: tasks.where((t) => t.mataKuliahId == mk.id).length,
            selesai: 0,
            belumSelesai: tasks.where((t) => t.mataKuliahId == mk.id).length,
            belumTerlambat: tasks.where((t) => t.mataKuliahId == mk.id).length,
            terlambat: 0,
          ),
        )
        .toList();
  }
}

class _ScrollPengaturanRepo extends PengaturanPengingatRepository {
  @override
  Future<PengaturanPengingat> getPengaturan() async =>
      const PengaturanPengingat(id: 1, pengingatAktif: true, jamSebelum: 24);
}

class _ScrollTugasRepo extends TugasRepository {
  final List<Tugas> tasks;
  _ScrollTugasRepo(this.tasks);

  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async =>
      tasks;

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async =>
      TugasRingkasan(
        total: tasks.length,
        selesai: 0,
        belumSelesai: tasks.length,
        belumTerlambat: tasks.length,
        terlambat: 0,
      );

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async =>
      tasks.take(limit).toList();

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async =>
      [
        StatistikBulananTugas(
          tahun: 2026,
          bulan: 12,
          periode: '2026-12',
          total: tasks.length,
          belumSelesai: tasks.length,
        ),
      ];

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async =>
      const [];

  @override
  Future<DataNotifikasiPengingat> getDataNotifikasiPengingat({
    DateTime? sekarang,
  }) async =>
      DataNotifikasiPengingat(
        pengaturan: const PengaturanPengingat(
          id: 1,
          pengingatAktif: true,
          jamSebelum: 24,
        ),
        terjadwal: tasks,
      );
}

Widget _wrapWithProviders({
  required Widget child,
  required List<MataKuliah> courses,
  required List<Tugas> tasks,
}) {
  final mhsRepo = _ScrollMahasiswaRepo(
    const Mahasiswa(
      id: 1,
      nama: 'Lucky Dwi Darmawan',
      nim: '362558302010',
      namaKampus: 'Politeknik Negeri Banyuwangi',
    ),
  );
  final mkRepo = _ScrollMataKuliahRepo(courses, tasks);
  final tugasRepo = _ScrollTugasRepo(tasks);
  final pengRepo = _ScrollPengaturanRepo();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => MahasiswaViewModel(repository: mhsRepo)..loadProfil(),
      ),
      ChangeNotifierProvider(
        create: (_) => MataKuliahViewModel(repository: mkRepo)..loadMataKuliah(),
      ),
      ChangeNotifierProvider(
        create: (_) => TugasViewModel(repository: tugasRepo)..loadTugas(),
      ),
      ChangeNotifierProvider(
        create: (_) => PengingatViewModel(
          pengaturanRepository: pengRepo,
          tugasRepository: tugasRepo,
        )..loadPengingat(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: child,
    ),
  );
}

void main() {
  final courses = List.generate(
    15,
    (i) => MataKuliah(
      id: i + 1,
      kodeMataKuliah: 'TRPL${100 + i}',
      namaMataKuliah: 'Mata Kuliah Panjang Ke-${i + 1}',
      namaDosen: 'Dosen Pengampu ${i + 1}',
      sks: 3,
      semester: 'Semester 5',
    ),
  );

  final tasks = List.generate(
    20,
    (i) => Tugas(
      id: i + 1,
      mataKuliahId: (i % 15) + 1,
      namaMataKuliah: 'Mata Kuliah Panjang Ke-${(i % 15) + 1}',
      kodeMataKuliah: 'TRPL${100 + (i % 15)}',
      judulTugas: 'Tugas Kuliah Item Ke-${i + 1}',
      deskripsi: 'Deskripsi panjang tugas ke-${i + 1} ' * 8,
      tenggat: DateTime(2026, 12, 20, 23, 59).add(Duration(days: i)),
      selesai: false,
    ),
  );

  testWidgets(
    'Seluruh halaman daftar dan ringkasan dapat di-scroll hingga item terakhir pada layar 320x568',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 1. BerandaScreen
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const BerandaScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Tugas Urgent'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tugas Urgent'), findsOneWidget);

      // 2. DaftarTugasScreen (20 tugas)
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const DaftarTugasScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Tugas Kuliah Item Ke-20'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tugas Kuliah Item Ke-20'), findsOneWidget);

      // 3. DaftarMataKuliahScreen (15 matkul) + dialog hapus scrollable
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const DaftarMataKuliahScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Mata Kuliah Panjang Ke-15'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mata Kuliah Panjang Ke-15'), findsOneWidget);

      // 4. RingkasanStatistikScreen & NotifikasiPengingatScreen
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const RingkasanStatistikScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const NotifikasiPengingatScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Tugas Kuliah Item Ke-20'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tugas Kuliah Item Ke-20'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Form (Login, Tambah/Edit Tugas, Tambah Matkul, Profil) dan Detail Tugas dapat di-scroll hingga tombol aksi saat keyboard muncul',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(() {
        tester.view.resetViewInsets();
        tester.binding.setSurfaceSize(null);
      });

      // 1. LoginScreen
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ayo mulai'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Ayo mulai'), findsOneWidget);

      // 2. TambahTugasScreen
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: TambahTugasScreen(tugasAwal: tasks.first),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Simpan Perubahan'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Simpan Perubahan'), findsOneWidget);

      // 3. TambahMataKuliahScreen
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const TambahMataKuliahScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Simpan Mata Kuliah'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Simpan Mata Kuliah'), findsOneWidget);

      // 4. PengaturanProfilScreen (mode edit)
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: const PengaturanProfilScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Edit Profil'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Simpan Perubahan'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Simpan Perubahan'), findsOneWidget);

      // 5. DetailTugasScreen + Dialog Hapus pada layar pendek
      await tester.pumpWidget(
        _wrapWithProviders(
          courses: courses,
          tasks: tasks,
          child: DetailTugasScreen(tugas: tasks.first),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Hapus Tugas'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Hapus Tugas'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
