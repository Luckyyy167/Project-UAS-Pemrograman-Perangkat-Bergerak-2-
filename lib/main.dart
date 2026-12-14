import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'core/services/notifikasi_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/taskora_bottom_navigation.dart';
import 'core/widgets/taskora_logo.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/courses/screens/daftar_mata_kuliah_screen.dart';
import 'features/courses/screens/tambah_mata_kuliah_screen.dart';
import 'features/home/screens/beranda_screen.dart';
import 'features/profile/screens/pengaturan_profil_screen.dart';
import 'features/reminder/screens/notifikasi_pengingat_screen.dart';
import 'features/statistics/screens/ringkasan_statistik_screen.dart';
import 'features/tasks/screens/daftar_tugas_screen.dart';
import 'features/tasks/screens/detail_tugas_screen.dart';
import 'features/tasks/screens/tambah_tugas_screen.dart';
import 'models/mata_kuliah.dart';
import 'models/tugas.dart';
import 'repositories/mahasiswa_repository.dart';
import 'repositories/mata_kuliah_repository.dart';
import 'repositories/pengaturan_pengingat_repository.dart';
import 'repositories/tugas_repository.dart';
import 'viewmodels/mahasiswa_viewmodel.dart';
import 'viewmodels/mata_kuliah_viewmodel.dart';
import 'viewmodels/pengingat_viewmodel.dart';
import 'viewmodels/tugas_viewmodel.dart';
import 'views/widgets/liquid_glass_container.dart';

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final notifikasiService = NotifikasiService();
  await notifikasiService.init();

  runApp(TaskoraApp(
    notifikasiService: notifikasiService,
  ));
}

/// Root widget aplikasi Taskora yang mendaftarkan seluruh ViewModel
/// dan menerapkan [AppTheme.light] secara global.
class TaskoraApp extends StatelessWidget {
  final MahasiswaRepository? mahasiswaRepository;
  final MataKuliahRepository? mataKuliahRepository;
  final TugasRepository? tugasRepository;
  final PengaturanPengingatRepository? pengaturanPengingatRepository;	
final NotifikasiService? notifikasiService;

  const TaskoraApp({
    super.key,
    this.mahasiswaRepository,
    this.mataKuliahRepository,
    this.tugasRepository,
    this.pengaturanPengingatRepository,
this.notifikasiService,
  });

  @override
  Widget build(BuildContext context) {
   
return MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => MahasiswaViewModel(
        repository: mahasiswaRepository,
      )..loadProfil(),
    ),
    ChangeNotifierProvider(
      create: (_) => MataKuliahViewModel(
        repository: mataKuliahRepository,
      )..loadMataKuliah(),
    ),
    ChangeNotifierProvider(
      create: (_) => TugasViewModel(
        repository: tugasRepository,
        notifikasiService: notifikasiService,
      )..loadTugas(),
    ),
    ChangeNotifierProvider(
      create: (_) => PengingatViewModel(
        pengaturanRepository: pengaturanPengingatRepository,
        tugasRepository: tugasRepository,
        notifikasiService: notifikasiService,
      )..loadPengingat(),
    ),
  ],
  child: MaterialApp(
    title: 'Taskora',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const TaskoraEntryScreen(),
  ),
);

  }
}

/// Gerbang awal aplikasi yang mengarahkan pengguna ke [LoginScreen]
/// jika profil mahasiswa lokal belum tersimpan, atau ke [TaskoraShell].
class TaskoraEntryScreen extends StatelessWidget {
  const TaskoraEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mahasiswaVM = context.watch<MahasiswaViewModel>();

    if (mahasiswaVM.isLoading &&
        !mahasiswaVM.sudahLogin &&
        mahasiswaVM.profil == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TaskoraLogo(size: TaskoraLogoSize.large),
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: AppColors.forest),
              const SizedBox(height: 12),
              Text(
                'Memuat data Taskora...',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!mahasiswaVM.sudahLogin) {
      return LoginScreen(
        onLoginSuccess: () {
          context.read<MataKuliahViewModel>().loadMataKuliah();
          context.read<TugasViewModel>().loadTugas();
          context.read<PengingatViewModel>().loadPengingat();
        },
      );
    }

    return const TaskoraShell();
  }
}

/// Shell utama aplikasi Taskora dengan 5 tab navigasi bawah:
/// Beranda, Tugas, Mata Kuliah, Statistik, dan Profil.
class TaskoraShell extends StatefulWidget {
  final int initialIndex;

  const TaskoraShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<TaskoraShell> createState() => _TaskoraShellState();
}

class _TaskoraShellState extends State<TaskoraShell> {
  late int _selectedIndex = widget.initialIndex;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  Route<T> _smoothRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _bukaNotifikasi() async {
    await Navigator.of(context).push(
      _smoothRoute(const NotifikasiPengingatScreen()),
    );
    if (!mounted) return;
    await context.read<PengingatViewModel>().loadPengingat();
  }

  Future<void> _bukaTambahTugas() async {
    final created = await Navigator.of(context).push<bool>(
      _smoothRoute(const TambahTugasScreen()),
    );
    if (created == true && mounted) {
      await Future.wait([
        context.read<TugasViewModel>().loadTugas(),
        context.read<MataKuliahViewModel>().loadMataKuliah(),
        context.read<PengingatViewModel>().loadPengingat(),
      ]);
    }
  }

  Future<void> _bukaTambahMataKuliah() async {
    final created = await Navigator.of(context).push<bool>(
      _smoothRoute(const TambahMataKuliahScreen()),
    );
    if (created == true && mounted) {
      await Future.wait([
        context.read<MataKuliahViewModel>().loadMataKuliah(),
        context.read<TugasViewModel>().loadTugas(),
      ]);
    }
  }

  Future<void> _bukaDetailTugas(Tugas tugas) async {
    final changed = await Navigator.of(context).push<bool>(
      _smoothRoute(DetailTugasScreen(tugas: tugas)),
    );
    if (changed == true && mounted) {
      await Future.wait([
        context.read<TugasViewModel>().loadTugas(),
        context.read<MataKuliahViewModel>().loadMataKuliah(),
        context.read<PengingatViewModel>().loadPengingat(),
      ]);
    }
  }

  void _bukaTugasUntukMataKuliah(MataKuliah matkul) {
    context.read<TugasViewModel>().setFilter(
          mataKuliahId: matkul.id,
          ubahMataKuliah: true,
        );
    _selectTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<PengingatViewModel>().jumlahBelumDibaca;

    final pages = [
      BerandaScreen(
        onNotificationTap: _bukaNotifikasi,
        onViewAllTasksTap: () => _selectTab(1),
        onViewAllCoursesTap: () => _selectTab(2),
        onAddTaskTap: _bukaTambahTugas,
        onAddCourseTap: _bukaTambahMataKuliah,
        onTaskTap: _bukaDetailTugas,
        onCourseTap: _bukaTugasUntukMataKuliah,
      ),
      DaftarTugasScreen(
        onNotificationTap: _bukaNotifikasi,
      ),
      DaftarMataKuliahScreen(
        onNotificationTap: _bukaNotifikasi,
        onCourseTap: _bukaTugasUntukMataKuliah,
      ),
      RingkasanStatistikScreen(
        onNotificationTap: _bukaNotifikasi,
      ),
      PengaturanProfilScreen(
        onNotificationTap: _bukaNotifikasi,
        unreadNotificationCount: unreadCount,
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: AmbientGlassBackground(),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            child: KeyedSubtree(
              key: ValueKey(_selectedIndex),
              child: pages[_selectedIndex],
            ),
          ),
        ],
      ),
      bottomNavigationBar: TaskoraBottomNavigation(
        selectedIndex: _selectedIndex,
        onTap: _selectTab,
      ),
    );
  }
}
