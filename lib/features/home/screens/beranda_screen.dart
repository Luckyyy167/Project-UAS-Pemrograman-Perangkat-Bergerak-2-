import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/taskora_bottom_navigation.dart';
import '../../../models/mata_kuliah.dart';
import '../../../models/statistik_tugas.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/mahasiswa_viewmodel.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import '../../../views/widgets/liquid_glass_container.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_summary_section.dart';
import '../widgets/urgent_task_section.dart';

/// Halaman Dashboard Beranda Taskora dengan ringkasan dinamis, pintasan mata kuliah,
/// dan daftar tugas urgent yang membaca data langsung dari SQLite via ViewModel.
class BerandaScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onViewAllTasksTap;
  final VoidCallback? onViewAllCoursesTap;
  final VoidCallback? onAddTaskTap;
  final VoidCallback? onAddCourseTap;
  final ValueChanged<Tugas>? onTaskTap;
  final ValueChanged<MataKuliah>? onCourseTap;
  final bool showBottomNavigation;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavTap;

  const BerandaScreen({
    super.key,
    this.onNotificationTap,
    this.onViewAllTasksTap,
    this.onViewAllCoursesTap,
    this.onAddTaskTap,
    this.onAddCourseTap,
    this.onTaskTap,
    this.onCourseTap,
    this.showBottomNavigation = false,
    this.bottomNavIndex = 0,
    this.onBottomNavTap,
  });

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  FilterStatusTugas _quickStatusFilter = FilterStatusTugas.semua;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    final mahasiswaVM = _maybeRead<MahasiswaViewModel>(context);
    final matkulVM = _maybeRead<MataKuliahViewModel>(context);
    final tugasVM = _maybeRead<TugasViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);

    await Future.wait([
      if (mahasiswaVM != null) mahasiswaVM.loadProfil(),
      if (matkulVM != null) matkulVM.loadMataKuliah(),
      if (tugasVM != null) tugasVM.loadTugas(),
      if (pengingatVM != null) pengingatVM.loadPengingat(),
    ]);
  }

  T? _maybeWatch<T>(BuildContext context) {
    try {
      return context.watch<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  List<Tugas> _resolveDashboardTasks(TugasViewModel tugasVM) {
    final sekarang = DateTime.now();
    switch (_quickStatusFilter) {
      case FilterStatusTugas.semua:
        final urgent = tugasVM.tugasMendekatiTenggat;
        if (urgent.isNotEmpty) {
          return urgent;
        }
        return tugasVM.tugas;
      case FilterStatusTugas.belumSelesai:
        return tugasVM.tugas
            .where((t) => t.statusDinamis(sekarang) == StatusTugas.belumSelesai)
            .toList();
      case FilterStatusTugas.terlambat:
        return tugasVM.tugas
            .where((t) => t.statusDinamis(sekarang) == StatusTugas.terlewat)
            .toList();
      case FilterStatusTugas.selesai:
        return tugasVM.tugas.where((t) => t.selesai).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mahasiswaVM = _maybeWatch<MahasiswaViewModel>(context);
    final matkulVM = _maybeWatch<MataKuliahViewModel>(context);
    final tugasVM = context.watch<TugasViewModel>();
    final pengingatVM = _maybeWatch<PengingatViewModel>(context);

    final daftarMatkul = matkulVM?.ringkasanMataKuliah ?? const [];
    final daftarUrgent = _resolveDashboardTasks(tugasVM);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          DashboardHeader(
            profil: mahasiswaVM?.profil,
            unreadNotificationCount: pengingatVM?.jumlahBelumDibaca ?? 0,
            onNotificationTap: widget.onNotificationTap,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.forest,
              onRefresh: _refreshAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  MediaQuery.of(context).padding.bottom + 124,
                ),
                children: [
                  if (tugasVM.isLoading && tugasVM.ringkasan.total == 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forest,
                        ),
                      ),
                    )
                  else if (tugasVM.errorMessage != null)
                    AppCard(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.overdue,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tugasVM.errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Coba Lagi',
                            isFullWidth: false,
                            onPressed: _refreshAll,
                          ),
                        ],
                      ),
                    )
                  else ...[
                    DashboardSummarySection(ringkasan: tugasVM.ringkasan),
                    const SizedBox(height: 16),
                    _buildQuickStatusChips(),
                    const SizedBox(height: 20),
                    _buildCoursesShortcutSection(daftarMatkul),
                    const SizedBox(height: 22),
                    UrgentTaskSection(
                      daftarTugas: daftarUrgent,
                      onTaskTap: widget.onTaskTap,
                      onViewAllTap: widget.onViewAllTasksTap,
                      onAddTaskTap: widget.onAddTaskTap,
                      emptyTitle: _quickStatusFilter == FilterStatusTugas.semua
                          ? 'Belum ada tugas'
                          : 'Tidak ada tugas pada kategori ini',
                      emptySubtitle: _quickStatusFilter ==
                              FilterStatusTugas.semua
                          ? 'Tambahkan tugas kuliah pertama kamu untuk mulai memantau tenggat.'
                          : 'Pilih kategori lain atau lihat seluruh daftar tugas.',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.onAddTaskTap != null
          ? Padding(
              padding: EdgeInsets.only(
                bottom: widget.showBottomNavigation
                    ? 0
                    : MediaQuery.of(context).padding.bottom + 88,
              ),
              child: Tooltip(
                message: 'Tambah Tugas',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onAddTaskTap,
                    child: const LiquidGlassContainer(
                      width: 60,
                      height: 60,
                      borderRadius: 30,
                      tintColor: AppColors.lime,
                      fillAlphaTop: 0.88,
                      fillAlphaBottom: 0.66,
                      blurSigma: 4.0,
                      child: Center(
                        child: Icon(
                          Icons.add_rounded,
                          size: 28,
                          color: AppColors.onLime,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: widget.showBottomNavigation
          ? TaskoraBottomNavigation(
              selectedIndex: widget.bottomNavIndex,
              onTap: widget.onBottomNavTap ?? (_) {},
            )
          : null,
    );
  }

  Widget _buildQuickStatusChips() {
    const opsi = [
      (FilterStatusTugas.semua, 'Semua'),
      (FilterStatusTugas.belumSelesai, 'Belum Selesai'),
      (FilterStatusTugas.terlambat, 'Terlewati'),
      (FilterStatusTugas.selesai, 'Selesai'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < opsi.length; i++) ...[
            ChoiceChip(
              label: Text(opsi[i].$2),
              selected: _quickStatusFilter == opsi[i].$1,
              showCheckmark: false,
              selectedColor: AppColors.forest,
              backgroundColor: Colors.white.withValues(alpha: 0.62),
              labelStyle: AppTextStyles.chipLabel.copyWith(
                color: _quickStatusFilter == opsi[i].$1
                    ? AppColors.onForest
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: _quickStatusFilter == opsi[i].$1
                    ? AppColors.lime.withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.75),
              ),
              onSelected: (_) {
                setState(() => _quickStatusFilter = opsi[i].$1);
              },
            ),
            if (i < opsi.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildCoursesShortcutSection(List<RingkasanMataKuliah> daftarMatkul) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mata Kuliah Saya',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sectionHeading,
              ),
            ),
            if (widget.onViewAllCoursesTap != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: widget.onViewAllCoursesTap,
                child: const Text('Semua'),
              ),
            if (widget.onAddCourseTap != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: widget.onAddCourseTap,
                child: const Text('+ Tambah'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (daftarMatkul.isEmpty)
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Belum ada mata kuliah terdaftar.',
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
                if (widget.onAddCourseTap != null)
                  AppButton(
                    label: 'Tambah',
                    isFullWidth: false,
                    height: 40,
                    onPressed: widget.onAddCourseTap,
                  ),
              ],
            ),
          )
        else
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: daftarMatkul.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = daftarMatkul[index];
                final mk = item.mataKuliah;
                return SizedBox(
                  width: 164,
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    onTap: widget.onCourseTap != null
                        ? () => widget.onCourseTap!(mk)
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.forest,
                            borderRadius:
                                BorderRadius.circular(AppTheme.pillRadius),
                          ),
                          child: Text(
                            mk.kodeMataKuliah,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.statusLabel.copyWith(
                              fontSize: 11,
                              color: AppColors.onForest,
                            ),
                          ),
                        ),
                        Text(
                          mk.namaMataKuliah,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${item.totalTugas} tugas',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}