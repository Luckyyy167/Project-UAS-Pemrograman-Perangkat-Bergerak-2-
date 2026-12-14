import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_counter.dart';
import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/animations/taskora_page_route.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/taskora_bottom_navigation.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/mata_kuliah.dart';
import '../../../models/statistik_tugas.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import 'tambah_mata_kuliah_screen.dart';

/// Halaman Daftar Mata Kuliah Taskora beserta ringkasan tugas dan progres per mata kuliah.
class DaftarMataKuliahScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAddCourseTap;
  final ValueChanged<MataKuliah>? onCourseTap;
  final bool showBottomNavigation;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavTap;

  const DaftarMataKuliahScreen({
    super.key,
    this.onNotificationTap,
    this.onAddCourseTap,
    this.onCourseTap,
    this.showBottomNavigation = false,
    this.bottomNavIndex = 2,
    this.onBottomNavTap,
  });

  @override
  State<DaftarMataKuliahScreen> createState() => _DaftarMataKuliahScreenState();
}

class _DaftarMataKuliahScreenState extends State<DaftarMataKuliahScreen> {
  int? _deletingCourseId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final mkVM = context.read<MataKuliahViewModel>();
      if (mkVM.ringkasanMataKuliah.isEmpty && !mkVM.isLoading) {
        mkVM.loadMataKuliah();
      }
    });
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

  Future<void> _bukaTambahMataKuliah({MataKuliah? edit}) async {
    if (edit == null && widget.onAddCourseTap != null) {
      widget.onAddCourseTap!();
      return;
    }
    await Navigator.of(context).push<bool>(
      TaskoraPageRoute(
        builder: (_) => TambahMataKuliahScreen(mataKuliahAwal: edit),
      ),
    );
  }

  Future<void> _konfirmasiHapus(RingkasanMataKuliah ringkasan) async {
    final mk = ringkasan.mataKuliah;
    if (mk.id == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          backgroundColor: AppColors.surface,
          title: const Text('Hapus Mata Kuliah'),
          content: Text(
            ringkasan.totalTugas > 0
                ? 'Mata kuliah "${mk.namaMataKuliah}" memiliki ${ringkasan.totalTugas} tugas terkait. Hapus mata kuliah beserta seluruh tugasnya?'
                : 'Yakin ingin menghapus mata kuliah "${mk.namaMataKuliah}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.overdue,
                foregroundColor: AppColors.surface,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    final mkVM = context.read<MataKuliahViewModel>();
    final tugasVM = _maybeRead<TugasViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    final messenger = ScaffoldMessenger.of(context);
    final exitDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    setState(() => _deletingCourseId = mk.id);
    if (exitDuration > Duration.zero) {
      await Future<void>.delayed(exitDuration);
      if (!mounted) return;
    }

    final ok = await mkVM.hapusMataKuliah(
      mk.id!,
      hapusTugasTerkait: ringkasan.totalTugas > 0,
    );
    if (!mounted) return;

    setState(() => _deletingCourseId = null);

    if (ok) {
      await tugasVM?.loadTugas();
      await pengingatVM?.loadPengingat();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Mata kuliah berhasil dihapus.'),
          backgroundColor: AppColors.completed,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(mkVM.error ?? 'Gagal menghapus mata kuliah.'),
          backgroundColor: AppColors.overdue,
        ),
      );
    }
  }

  List<RingkasanMataKuliah> _resolveItems(MataKuliahViewModel mkVM) {
    if (mkVM.ringkasanMataKuliah.isNotEmpty) {
      return mkVM.ringkasanMataKuliah;
    }
    return mkVM.mataKuliah
        .map((mk) => RingkasanMataKuliah(mataKuliah: mk))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final mkVM = context.watch<MataKuliahViewModel>();
    final tugasVM = _maybeWatch<TugasViewModel>(context);
    final pengingatVM = _maybeWatch<PengingatViewModel>(context);

    final items = _resolveItems(mkVM);
    final totalTugas = tugasVM?.ringkasan.total ??
        items.fold<int>(0, (sum, item) => sum + item.totalTugas);
    final totalSelesai = tugasVM?.ringkasan.selesai ??
        items.fold<int>(0, (sum, item) => sum + item.selesai);
    final persenTuntas = totalTugas == 0
        ? 0
        : ((totalSelesai / totalTugas) * 100).round();
    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.normal,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Mata Kuliah',
            subtitle: '${items.length} mata kuliah semester aktif',
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: AppColors.onLime,
                size: 22,
              ),
            ),
            onNotificationTap: widget.onNotificationTap,
            unreadNotificationCount: pengingatVM?.jumlahBelumDibaca ?? 0,
            bottom: const OfflineBanner(),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.forest,
              onRefresh: () async {
                final tugasRefresh = _maybeRead<TugasViewModel>(context);
                await mkVM.loadMataKuliah();
                await tugasRefresh?.loadTugas();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  MediaQuery.of(context).padding.bottom + 156,
                ),
                children: [
                  if (mkVM.isLoading && items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forest,
                        ),
                      ),
                    )
                  else if (mkVM.error != null && items.isEmpty)
                    TaskoraAnimatedEntrance(
                      index: 0,
                      child: AppCard(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.overdue,
                              size: 36,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              mkVM.error!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body,
                            ),
                            const SizedBox(height: 12),
                            AppButton(
                              label: 'Coba Lagi',
                              isFullWidth: false,
                              onPressed: mkVM.loadMataKuliah,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    TaskoraAnimatedEntrance(
                      index: 0,
                      child: AppCard(
                        color: AppColors.lime,
                        borderColor: AppColors.lime,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SummaryColumn(
                                label: 'Mata Kuliah',
                                value: items.length,
                              ),
                            ),
                            Expanded(
                              child: _SummaryColumn(
                                label: 'Total Tugas',
                                value: totalTugas,
                              ),
                            ),
                            Expanded(
                              child: _SummaryColumn(
                                label: 'Tuntas',
                                value: persenTuntas,
                                suffix: '%',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TaskoraAnimatedEntrance(
                      index: 1,
                      slideBegin: const Offset(0, 0.03),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Semua Mata Kuliah',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sectionHeading,
                            ),
                          ),
                          AppButton(
                            label: '+ Tambah',
                            variant: AppButtonVariant.text,
                            isFullWidth: false,
                            height: 44,
                            onPressed: () => _bukaTambahMataKuliah(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: switchDuration,
                      switchInCurve: TaskoraAnimationConfig.easeOutExpo,
                      switchOutCurve: Curves.easeInCubic,
                      child: items.isEmpty
                          ? TaskoraAnimatedEntrance(
                              key: const ValueKey('empty_mata_kuliah'),
                              index: 2,
                              scaleBegin: 0.96,
                              child: AppCard(
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.menu_book_outlined,
                                      size: 40,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Belum ada mata kuliah',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.cardTitle,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tambahkan mata kuliah semester ini untuk mulai mengelompokkan tugas.',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodySecondary,
                                    ),
                                    const SizedBox(height: 14),
                                    AppButton(
                                      label: 'Tambah Mata Kuliah',
                                      icon: Icons.add_rounded,
                                      isFullWidth: false,
                                      onPressed: () => _bukaTambahMataKuliah(),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              key: const ValueKey('list_mata_kuliah'),
                              children: [
                                for (var i = 0; i < items.length; i++) ...[
                                  _AnimatedCourseItemWrapper(
                                    key: ValueKey(
                                      'course_${items[i].mataKuliah.id ?? i}',
                                    ),
                                    index: i + 2,
                                    isDeleting: _deletingCourseId != null &&
                                        items[i].mataKuliah.id ==
                                            _deletingCourseId,
                                    child: _CourseItemCard(
                                      ringkasan: items[i],
                                      onTap: widget.onCourseTap != null
                                          ? () => widget.onCourseTap!(
                                                items[i].mataKuliah,
                                              )
                                          : null,
                                      onEdit: () => _bukaTambahMataKuliah(
                                        edit: items[i].mataKuliah,
                                      ),
                                      onDelete: () =>
                                          _konfirmasiHapus(items[i]),
                                    ),
                                  ),
                                  if (i < items.length - 1)
                                    const SizedBox(height: 12),
                                ],
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: widget.showBottomNavigation
              ? 0
              : MediaQuery.of(context).padding.bottom + 88,
        ),
        child: FloatingActionButton(
          heroTag: 'fab_daftar_mata_kuliah',
          onPressed: () => _bukaTambahMataKuliah(),
          tooltip: 'Tambah Mata Kuliah',
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
      bottomNavigationBar: widget.showBottomNavigation
          ? TaskoraBottomNavigation(
              selectedIndex: widget.bottomNavIndex,
              onTap: widget.onBottomNavTap ?? (_) {},
            )
          : null,
    );
  }
}

class _AnimatedCourseItemWrapper extends StatelessWidget {
  final int index;
  final bool isDeleting;
  final Widget child;

  const _AnimatedCourseItemWrapper({
    super.key,
    required this.index,
    required this.isDeleting,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final exitDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return TaskoraAnimatedEntrance(
      index: index,
      child: AnimatedOpacity(
        opacity: isDeleting ? 0.0 : 1.0,
        duration: exitDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: isDeleting ? 0.94 : 1.0,
          duration: exitDuration,
          curve: Curves.easeOutCubic,
          child: child,
        ),
      ),
    );
  }
}

class _SummaryColumn extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;

  const _SummaryColumn({
    required this.label,
    required this.value,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onLime.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 4),
        TaskoraAnimatedCounter(
          value: value,
          suffix: suffix,
          style: AppTextStyles.statLarge.copyWith(
            color: AppColors.onLime,
            fontSize: 28,
          ),
        ),
      ],
    );
  }
}

class _CourseItemCard extends StatelessWidget {
  final RingkasanMataKuliah ringkasan;
  final VoidCallback? onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseItemCard({
    required this.ringkasan,
    this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final mk = ringkasan.mataKuliah;
    final persen = ringkasan.persentaseSelesai.round();
    final progressValue = (ringkasan.persentaseSelesai / 100).clamp(0.0, 1.0);

    final StatusTugas badgeStatus;
    final String badgeLabel;
    if (ringkasan.terlambat > 0) {
      badgeStatus = StatusTugas.terlewat;
      badgeLabel = '${ringkasan.terlambat} Terlewati Tenggat';
    } else if (ringkasan.belumSelesai > 0) {
      badgeStatus = StatusTugas.belumSelesai;
      badgeLabel = '${ringkasan.belumSelesai} Belum Selesai';
    } else if (ringkasan.totalTugas > 0) {
      badgeStatus = StatusTugas.selesai;
      badgeLabel = 'Semua Selesai';
    } else {
      badgeStatus = StatusTugas.belumSelesai;
      badgeLabel = 'Belum Ada Tugas';
    }

    final barColor = ringkasan.totalTugas > 0 && persen == 100
        ? AppColors.completed
        : ringkasan.terlambat > 0
            ? AppColors.forest
            : AppColors.lime;

    final detailParts = <String>[
      mk.kodeMataKuliah,
      '${mk.sks} SKS',
      if (mk.semester.trim().isNotEmpty) mk.semester.trim(),
    ];

    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );
    final progressDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.slow,
    );

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mk.namaMataKuliah,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.courseTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detailParts.join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${mk.namaDosen} • ${ringkasan.selesai}/${ringkasan.totalTugas} tugas selesai',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Aksi mata kuliah',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedSwitcher(
                    duration: switchDuration,
                    child: KeyedSubtree(
                      key: ValueKey('$badgeStatus-$badgeLabel'),
                      child: StatusBadge(
                        status: badgeStatus,
                        customLabel: badgeLabel,
                        size: StatusBadgeSize.compact,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TaskoraAnimatedCounter(
                value: persen,
                suffix: '%',
                style: AppTextStyles.statusLabel.copyWith(
                  color: AppColors.forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressValue),
            duration: progressDuration,
            curve: TaskoraAnimationConfig.easeOutExpo,
            builder: (context, animatedProgress, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                child: LinearProgressIndicator(
                  value: animatedProgress,
                  minHeight: 7,
                  backgroundColor: AppColors.trackNeutral,
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}