import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/features/home/screens/beranda_screen.dart';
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

class _FakeMahasiswaRepo extends MahasiswaRepository {
  final Mahasiswa? profil;
  _FakeMahasiswaRepo(this.profil);

  @override
  Future<Mahasiswa?> getProfilMahasiswa() async => profil;
}

class _FakeMataKuliahRepo extends MataKuliahRepository {
  final List<MataKuliah> courses;
  final List<Tugas> tasks;
  _FakeMataKuliahRepo(this.courses, this.tasks);

  @override
  Future<List<MataKuliah>> getAllMataKuliah() async => courses;

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanMataKuliah({
    DateTime? sekarang,
  }) async {
    return courses.map((mk) {
      final tMk = tasks.where((t) => t.mataKuliahId == mk.id).toList();
      final selesai = tMk.where((t) => t.selesai).length;
      final terlambat = tMk.where((t) => t.isTerlambat(sekarang)).length;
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

class _FakeTugasRepo extends TugasRepository {
  final List<Tugas> items;
  _FakeTugasRepo(this.items);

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
    return items;
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    final total = items.length;
    final selesai = items.where((t) => t.selesai).length;
    final terlambat = items.where((t) => t.isTerlambat(now)).length;
    return TugasRingkasan(
      total: total,
      selesai: selesai,
      belumSelesai: total - selesai,
      terlambat: terlambat,
      belumTerlambat: total - selesai - terlambat,
    );
  }

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async {
    return items.where((t) => !t.selesai).take(limit).toList();
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async =>
      const [];

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async =>
      const [];

  @override
  Future<DataNotifikasiPengingat> getDataNotifikasiPengingat({
    DateTime? sekarang,
  }) async {
    return DataNotifikasiPengingat(
      pengaturan: const PengaturanPengingat(),
      terlewatiTenggat: items.where((t) => t.isTerlambat(sekarang)).toList(),
    );
  }
}

class _FakePengaturanRepo extends PengaturanPengingatRepository {
  @override
  Future<PengaturanPengingat> getPengaturan() async =>
      const PengaturanPengingat();
}

Widget _buildTestApp({
  required Mahasiswa? profil,
  required List<MataKuliah> courses,
  required List<Tugas> tasks,
  VoidCallback? onNotificationTap,
  VoidCallback? onViewAllTasksTap,
  ValueChanged<Tugas>? onTaskTap,
  VoidCallback? onAddTaskTap,
}) {
  final tugasRepo = _FakeTugasRepo(tasks);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => MahasiswaViewModel(
          repository: _FakeMahasiswaRepo(profil),
        ),
      ),
      ChangeNotifierProvider(
        create: (_) => MataKuliahViewModel(
          repository: _FakeMataKuliahRepo(courses, tasks),
        ),
      ),
      ChangeNotifierProvider(
        create: (_) => TugasViewModel(repository: tugasRepo),
      ),
      ChangeNotifierProvider(
        create: (_) => PengingatViewModel(
          pengaturanRepository: _FakePengaturanRepo(),
          tugasRepository: tugasRepo,
        ),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: BerandaScreen(
        showBottomNavigation: true,
        onNotificationTap: onNotificationTap,
        onViewAllTasksTap: onViewAllTasksTap,
        onTaskTap: onTaskTap,
        onAddTaskTap: onAddTaskTap,
      ),
    ),
  );
}

void main() {
  testWidgets('BerandaScreen menampilkan kondisi kosong saat belum ada tugas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _buildTestApp(
        profil: const Mahasiswa(
          nama: 'Lucky Dwi',
          nim: '362558302010',
          namaKampus: 'Poliwangi',
        ),
        courses: const [],
        tasks: const [],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Lucky Dwi!'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(find.text('Belum ada mata kuliah terdaftar.'), findsOneWidget);
  });

  testWidgets('BerandaScreen menampilkan statistik akurat dan navigasi ke detail tugas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    const mk = MataKuliah(
      id: 1,
      kodeMataKuliah: 'TIF304',
      namaMataKuliah: 'Pemrograman Mobile',
      namaDosen: 'Bu Sari',
    );
    final tasks = [
      Tugas(
        id: 10,
        mataKuliahId: 1,
        judulTugas: 'Proyek UAS Flutter',
        deskripsi: 'CRUD SQLite',
        tenggat: now.subtract(const Duration(days: 2)),
        selesai: false,
        namaMataKuliah: 'Pemrograman Mobile',
        kodeMataKuliah: 'TIF304',
      ),
      Tugas(
        id: 11,
        mataKuliahId: 1,
        judulTugas: 'Tugas Normalisasi',
        deskripsi: 'ERD',
        tenggat: now.add(const Duration(days: 1)),
        selesai: false,
        namaMataKuliah: 'Pemrograman Mobile',
        kodeMataKuliah: 'TIF304',
      ),
      Tugas(
        id: 12,
        mataKuliahId: 1,
        judulTugas: 'Simulasi VLAN',
        deskripsi: 'Selesai',
        tenggat: now.subtract(const Duration(days: 1)),
        selesai: true,
        selesaiPada: now,
        namaMataKuliah: 'Pemrograman Mobile',
        kodeMataKuliah: 'TIF304',
      ),
    ];

    Tugas? tappedTask;
    var notifTapped = false;
    var viewAllTapped = false;

    await tester.pumpWidget(
      _buildTestApp(
        profil: const Mahasiswa(
          nama: 'Mahasiswa',
          nim: '362355401001',
          namaKampus: 'Politeknik Negeri Banyuwangi',
        ),
        courses: const [mk],
        tasks: tasks,
        onNotificationTap: () => notifTapped = true,
        onViewAllTasksTap: () => viewAllTapped = true,
        onTaskTap: (t) => tappedTask = t,
      ),
    );
    await tester.pumpAndSettle();

    // 1 selesai dari 3 total = 33%
    expect(find.text('Halo, Mahasiswa!'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('1 Terlewati Tenggat'), findsOneWidget);
    expect(find.text('3 tugas'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    expect(notifTapped, isTrue);

    final mainScrollable = find
        .descendant(
          of: find.byType(RefreshIndicator),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      find.text('Proyek UAS Flutter'),
      200,
      scrollable: mainScrollable,
    );
    expect(find.text('Proyek UAS Flutter'), findsOneWidget);

    await tester.ensureVisible(find.text('Proyek UAS Flutter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proyek UAS Flutter'));
    expect(tappedTask?.id, 10);

    await tester.scrollUntilVisible(
      find.text('Lihat Semua'),
      -200,
      scrollable: mainScrollable,
    );
    await tester.ensureVisible(find.text('Lihat Semua'));
    await tester.tap(find.text('Lihat Semua'));
    expect(viewAllTapped, isTrue);
  });
}
