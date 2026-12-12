import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'models/tugas.dart';
import 'viewmodels/mahasiswa_viewmodel.dart';
import 'viewmodels/mata_kuliah_viewmodel.dart';
import 'viewmodels/tugas_viewmodel.dart';

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MahasiswaViewModel()..loadProfil(),
        ),
        ChangeNotifierProvider(
          create: (_) => MataKuliahViewModel()..loadMataKuliah(),
        ),
        ChangeNotifierProvider(create: (_) => TugasViewModel()..loadTugas()),
      ],
      child: const CLASSROOMApp(),
    ),
  );
}

// ============================================================
// DESIGN SYSTEM
// ============================================================

const Color bg = Color(0xFFF5F8FF);
const Color surface = Colors.white;
const Color surfaceHigh = Color(0xFFEAF1FF);
const Color primary = Color(0xFF2563EB);
const Color primaryBright = Color(0xFF3B82F6);
const Color muted = Color(0xFF8491A5);
const Color outline = Color(0xFFE5EAF2);
const Color success = Color(0xFF16A36A);
const Color warning = Color(0xFFF59E0B);
const Color error = Color(0xFFEF4444);
const Color info = Color(0xFF0EA5E9);
const Color textDark = Color(0xFF1E293B);
const Color textSecondary = Color(0xFF64748B);

const List<Color> courseColors = [
  Color(0xFF3B82F6),
  Color(0xFF8B5CF6),
  Color(0xFFF59E0B),
  Color(0xFF10B981),
];

// ============================================================
// APP
// ============================================================

class CLASSROOMApp extends StatelessWidget {
  const CLASSROOMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CLASSROOM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          surface: surface,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: textDark,
          elevation: 0,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// ============================================================
// MAIN SCREEN
// ============================================================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Dashboard',
    'Daftar Tugas',
    'Mata Kuliah',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardPage(),
      const TasksPage(),
      const CoursesPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: IndexedStack(index: selectedIndex, children: pages),
            ),
          ],
        ),
      ),
      floatingActionButton: selectedIndex == 0 || selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => showTaskDialog(context),
              backgroundColor: primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Tugas'),
            )
          : null,
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 350;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 12 : 20,
            12,
            compact ? 12 : 20,
            10,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'CLASSROOM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      titles[selectedIndex],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  context.read<MahasiswaViewModel>().loadProfil();
                  context.read<TugasViewModel>().loadTugas();
                  context.read<MataKuliahViewModel>().loadMataKuliah();
                },
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: outline)),
      ),
      child: NavigationBar(
        height: 68,
        backgroundColor: surface,
        indicatorColor: surfaceHigh,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Kuliah',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tugasVM = context.watch<TugasViewModel>();
    final mataKuliahVM = context.watch<MataKuliahViewModel>();

    final tugas = tugasVM.tugas;
    final mataKuliah = mataKuliahVM.mataKuliah;

    final selesai = tugas.where((t) => t.selesai).length;
    final belumSelesai = tugas.length - selesai;

    final terlambat = tugas.where((t) {
      return !t.selesai && t.tenggat.isBefore(DateTime.now());
    }).length;

    final terbaru = [...tugas]..sort((a, b) => a.tenggat.compareTo(b.tenggat));

    return RefreshIndicator(
      onRefresh: () async {
        await tugasVM.loadTugas();
        await mataKuliahVM.loadMataKuliah();
      },
      child: LayoutBuilder(
        builder: (context, pageConstraints) {
          final horizontalPadding = pageConstraints.maxWidth < 400
              ? 14.0
              : 20.0;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              10,
              horizontalPadding,
              110,
            ),
            children: [
              _welcomeCard(pageConstraints.maxWidth),
              const SizedBox(height: 22),

              const SectionHeading(
                title: 'Ringkasan Aktivitas',
                subtitle: 'Pantau progres akademik kamu',
              ),
              const SizedBox(height: 14),

              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 480;

                  return GridView.count(
                    crossAxisCount: wide ? 2 : 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: wide ? 2.5 : 3.6,
                    children: [
                      StatCard(
                        title: 'Total Tugas',
                        value: '${tugas.length}',
                        icon: Icons.assignment_rounded,
                        color: primary,
                      ),
                      StatCard(
                        title: 'Selesai',
                        value: '$selesai',
                        icon: Icons.check_circle_rounded,
                        color: success,
                      ),
                      StatCard(
                        title: 'Belum Selesai',
                        value: '$belumSelesai',
                        icon: Icons.pending_actions_rounded,
                        color: warning,
                      ),
                      StatCard(
                        title: 'Terlambat',
                        value: '$terlambat',
                        icon: Icons.warning_rounded,
                        color: error,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              const SectionHeading(
                title: 'Mata Kuliah',
                subtitle: 'Jumlah mata kuliah terdaftar',
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: outline),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surfaceHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${mataKuliah.length} Mata Kuliah',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          const Text(
                            'Terdaftar dalam sistem',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const SectionHeading(
                title: 'Tugas Terdekat',
                subtitle: 'Jangan sampai melewati tenggat',
              ),
              const SizedBox(height: 12),

              if (terbaru.where((t) => !t.selesai).isEmpty)
                const EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'Tidak ada tugas',
                  subtitle: 'Semua tugas sudah selesai atau belum ditambahkan.',
                )
              else
                ...terbaru
                    .where((t) => !t.selesai)
                    .take(4)
                    .map((t) => TaskCard(tugas: t)),
            ],
          );
        },
      ),
    );
  }

  Widget _welcomeCard(double width) {
    final compact = width < 350;

    return Container(
      padding: EdgeInsets.all(compact ? 17 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang! 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 20 : 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Atur jadwal, kelola tugas, dan pantau aktivitas perkuliahanmu dalam satu aplikasi.',
            style: TextStyle(color: Colors.white, height: 1.5, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TASKS PAGE
// ============================================================

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'Semua';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tugasVM = context.watch<TugasViewModel>();

    final filteredTasks = tugasVM.tugas.where((t) {
      final keyword = searchController.text.toLowerCase();

      final cocokKeyword =
          t.judulTugas.toLowerCase().contains(keyword) ||
          t.deskripsi.toLowerCase().contains(keyword);

      bool cocokFilter = true;

      if (selectedFilter == 'Belum Selesai') {
        cocokFilter = !t.selesai;
      } else if (selectedFilter == 'Selesai') {
        cocokFilter = t.selesai;
      } else if (selectedFilter == 'Terlambat') {
        cocokFilter = !t.selesai && t.tenggat.isBefore(DateTime.now());
      }

      return cocokKeyword && cocokFilter;
    }).toList()..sort((a, b) => a.tenggat.compareTo(b.tenggat));

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 400 ? 14.0 : 20.0;

        return ListView(
          padding: EdgeInsets.fromLTRB(padding, 10, padding, 110),
          children: [
            const SectionHeading(
              title: 'Semua Tugas',
              subtitle: 'Kelola seluruh tugas perkuliahanmu',
            ),
            const SizedBox(height: 16),

            TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari tugas...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: outline),
                ),
              ),
            ),

            const SizedBox(height: 14),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Belum Selesai', 'Selesai', 'Terlambat']
                    .map((filter) {
                      final active = selectedFilter == filter;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: active,
                          onSelected: (_) {
                            setState(() => selectedFilter = filter);
                          },
                          selectedColor: surfaceHigh,
                          labelStyle: TextStyle(
                            color: active ? primary : textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
            ),

            const SizedBox(height: 16),

            if (filteredTasks.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Tugas tidak ditemukan',
                subtitle: 'Coba ubah pencarian atau filter tugas.',
              )
            else
              ...filteredTasks.map((t) => TaskCard(tugas: t)),
          ],
        );
      },
    );
  }
}

// ============================================================
// COURSES PAGE
// ============================================================

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<MataKuliahViewModel>().mataKuliah;

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 400 ? 14.0 : 20.0;

        return ListView(
          padding: EdgeInsets.fromLTRB(padding, 10, padding, 30),
          children: [
            const SectionHeading(
              title: 'Mata Kuliah',
              subtitle: 'Daftar mata kuliah yang kamu ikuti',
            ),
            const SizedBox(height: 16),

            if (courses.isEmpty)
              const EmptyState(
                icon: Icons.menu_book_rounded,
                title: 'Belum ada mata kuliah',
                subtitle: 'Data mata kuliah belum tersedia di database.',
              )
            else
              ...courses.asMap().entries.map((entry) {
                final index = entry.key;
                final course = entry.value;
                final color = courseColors[index % courseColors.length];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: color,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              course.namaMataKuliah,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textDark,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              course.kodeMataKuliah,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

// ============================================================
// PROFILE PAGE
// ============================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final mahasiswaVM = context.watch<MahasiswaViewModel>();
    final profil = mahasiswaVM.profil;
    final memuat = mahasiswaVM.isLoading;
    final gagal = mahasiswaVM.error != null;

    final nama = profil?.nama.trim() ?? '';
    final judul = nama.isNotEmpty
        ? nama
        : memuat
        ? 'Memuat profil...'
        : 'Profil Mahasiswa';

    final subjudul = memuat
        ? 'Membaca data profil dari database.'
        : gagal
        ? 'Data profil gagal dimuat dari database.'
        : profil == null
        ? 'Data profil belum tersedia di database.'
        : 'Kelola aktivitas akademik dengan lebih mudah';

    final nim = _nilaiProfil(profil?.nim, memuat: memuat, gagal: gagal);
    final kampus = _nilaiProfil(
      profil?.namaKampus,
      memuat: memuat,
      gagal: gagal,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 400 ? 14.0 : 22.0;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            const SizedBox(height: 20),

            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: surfaceHigh,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 55,
                  color: primary,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textDark,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subjudul,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 12),
            ),

            const SizedBox(height: 30),

            _profileItem(Icons.badge_outlined, 'NIM', nim),
            _profileItem(Icons.account_balance_outlined, 'Kampus', kampus),
            _profileItem(Icons.school_outlined, 'Aplikasi', 'CLASSROOM'),
            _profileItem(
              Icons.layers_outlined,
              'Arsitektur',
              'MVVM + Provider',
            ),
            _profileItem(Icons.storage_rounded, 'Database', 'SQLite'),
            _profileItem(Icons.info_outline_rounded, 'Versi', '1.0.0'),
          ],
        );
      },
    );
  }

  String _nilaiProfil(
    String? nilai, {
    required bool memuat,
    required bool gagal,
  }) {
    final teks = nilai?.trim() ?? '';
    if (teks.isNotEmpty) return teks;
    if (memuat) return 'Memuat...';
    if (gagal) return 'Gagal dimuat';
    return 'Belum tersedia';
  }

  Widget _profileItem(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: outline),
      ),
      child: Row(
        children: [
          Icon(icon, color: primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TASK CARD
// ============================================================

class TaskCard extends StatelessWidget {
  final Tugas tugas;

  const TaskCard({super.key, required this.tugas});

  @override
  Widget build(BuildContext context) {
    final terlambat = !tugas.selesai && tugas.tenggat.isBefore(DateTime.now());

    final statusColor = tugas.selesai
        ? success
        : terlambat
        ? error
        : warning;

    final statusText = tugas.selesai
        ? 'Selesai'
        : terlambat
        ? 'Terlambat'
        : 'Belum selesai';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: tugas.selesai,
            activeColor: success,
            visualDensity: VisualDensity.compact,
            onChanged: (value) async {
              if (tugas.id != null) {
                await context.read<TugasViewModel>().ubahStatusTugas(
                  tugas.id!,
                  value ?? false,
                );
              }
            },
          ),

          const SizedBox(width: 4),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tugas.judulTugas,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    decoration: tugas.selesai
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),

                if (tugas.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    tugas.deskripsi,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: textSecondary, fontSize: 12),
                  ),
                ],

                const SizedBox(height: 9),

                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: muted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatDate(tugas.tenggat),
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            iconSize: 21,
            onSelected: (value) {
              if (value == 'edit') {
                showTaskDialog(context, tugas: tugas);
              } else if (value == 'delete') {
                confirmDeleteTask(context, tugas);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STAT CARD
// ============================================================

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: outline),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SECTION HEADING
// ============================================================

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 45, color: muted),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textDark,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ADD / EDIT TASK DIALOG
// ============================================================

Future<void> showTaskDialog(BuildContext context, {Tugas? tugas}) async {
  final formKey = GlobalKey<FormState>();

  final judulController = TextEditingController(text: tugas?.judulTugas ?? '');

  final deskripsiController = TextEditingController(
    text: tugas?.deskripsi ?? '',
  );

  final courses = context.read<MataKuliahViewModel>().mataKuliah;

  if (courses.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Belum ada mata kuliah di database.')),
    );

    judulController.dispose();
    deskripsiController.dispose();
    return;
  }

  int? selectedCourseId = tugas?.mataKuliahId ?? courses.first.id;

  DateTime selectedDate =
      tugas?.tenggat ?? DateTime.now().add(const Duration(days: 1));

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: surface,
            title: Text(
              tugas == null ? 'Tambah Tugas' : 'Edit Tugas',
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: judulController,
                        decoration: const InputDecoration(
                          labelText: 'Judul Tugas',
                          prefixIcon: Icon(Icons.assignment_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Judul tugas wajib diisi';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: deskripsiController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<int>(
                        initialValue: selectedCourseId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                          prefixIcon: Icon(Icons.menu_book_outlined),
                        ),
                        items: courses.map((course) {
                          return DropdownMenuItem<int>(
                            value: course.id,
                            child: Text(
                              course.namaMataKuliah,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCourseId = value;
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.calendar_month_rounded,
                          color: primary,
                        ),
                        title: const Text('Tenggat Tugas'),
                        subtitle: Text(formatDate(selectedDate)),
                        trailing: TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              setDialogState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                          child: const Text('Pilih'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Batal'),
              ),

              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) {
                    return;
                  }

                  if (selectedCourseId == null) return;

                  final newTask = Tugas(
                    id: tugas?.id,
                    mataKuliahId: selectedCourseId!,
                    judulTugas: judulController.text.trim(),
                    deskripsi: deskripsiController.text.trim(),
                    tenggat: selectedDate,
                    selesai: tugas?.selesai ?? false,
                  );

                  try {
                    final vm = context.read<TugasViewModel>();

                    if (tugas == null) {
                      await vm.tambahTugas(newTask);
                    } else {
                      await vm.ubahTugas(newTask);
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  } catch (e) {
                    if (dialogContext.mounted) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Gagal menyimpan tugas: $e')),
                      );
                    }
                  }
                },
                child: Text(tugas == null ? 'Simpan' : 'Perbarui'),
              ),
            ],
          );
        },
      );
    },
  );

  judulController.dispose();
  deskripsiController.dispose();
}

// ============================================================
// DELETE TASK
// ============================================================

Future<void> confirmDeleteTask(BuildContext context, Tugas tugas) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Yakin ingin menghapus tugas "${tugas.judulTugas}"?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: error),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  if (confirm == true && tugas.id != null && context.mounted) {
    await context.read<TugasViewModel>().hapusTugas(tugas.id!);
  }
}

// ============================================================
// DATE FORMAT
// ============================================================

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
