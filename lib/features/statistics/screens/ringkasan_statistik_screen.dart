import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_counter.dart';
import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/taskora_bottom_navigation.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/statistik_tugas.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import '../../tasks/screens/detail_tugas_screen.dart';
import '../widgets/statistik_bulanan_chart.dart';

/// Halaman Ringkasan & Statistik Taskora berbasis data agregasi SQLite.
class RingkasanStatistikScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final ValueChanged<Tugas>? onTaskTap;
  final bool showBottomNavigation;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavTap;

  const RingkasanStatistikScreen({
    super.key,
    this.onNotificationTap,
    this.onTaskTap,
    this.showBottomNavigation = false,
    this.bottomNavIndex = 3,
    this.onBottomNavTap,
  });

  @override
  State<RingkasanStatistikScreen> createState() =>
      _RingkasanStatistikScreenState();
}

class _RingkasanStatistikScreenState extends State<RingkasanStatistikScreen> {
  static const List<String> _bulanSingkat = [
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    final tugasVM = context.read<TugasViewModel>();
    final mkVM = _maybeRead<MataKuliahViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    await Future.wait([
      tugasVM.loadTugas(),
      if (mkVM != null) mkVM.loadMataKuliah(),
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

  String _formatRentangPeriode(List<StatistikBulananTugas> data) {
    if (data.isEmpty) return '';
    final awal = data.first;
    final akhir = data.last;
    final bAwal = _bulanSingkat[(awal.bulan - 1).clamp(0, 11)];
    final bAkhir = _bulanSingkat[(akhir.bulan - 1).clamp(0, 11)];
    return '$bAwal - $bAkhir ${akhir.tahun}';
  }

  Future<void> _bukaDetailTugas(Tugas tugas) async {
    if (widget.onTaskTap != null) {
      widget.onTaskTap!(tugas);
      return;
    }
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => DetailTugasScreen(tugas: tugas)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tugasVM = context.watch<TugasViewModel>();
    final pengingatVM = _maybeWatch<PengingatViewModel>(context);

    final ringkasan = tugasVM.ringkasan;
    final bulanan = tugasVM.statistikBulanan;
    final perMatkul = tugasVM.ringkasanPerMataKuliah;
    final sekarang = DateTime.now();
    final tugasTerlewat = tugasVM.tugasMendekatiTenggat
        .where((t) => t.isTerlambat(sekarang))
        .toList();

    final rentangLabel = _formatRentangPeriode(bulanan);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Ringkasan & Statistik',
            subtitle: 'Analisis progres tugas kuliah',
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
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
              onRefresh: _refreshAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  MediaQuery.of(context).padding.bottom + 116,
                ),
                children: [
                  if (tugasVM.isLoading && ringkasan.total == 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forest,
                        ),
                      ),
                    )
                  else if (tugasVM.errorMessage != null)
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
                      ),
                    )
                  else ...[
                    TaskoraAnimatedEntrance(
                      index: 0,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Ringkasan Tugas Bulanan',
                                    style: AppTextStyles.cardTitle,
                                  ),
                                ),
                                if (rentangLabel.isNotEmpty)
                                  Text(
                                    rentangLabel,
                                    style: AppTextStyles.caption,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final gauge = Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    RingkasanCircularGauge(
                                      percentage: ringkasan.persentaseSelesai,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${ringkasan.selesai}/${ringkasan.total} tuntas',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                );

                                if (constraints.maxWidth < 290) {
                                  return Column(
                                    children: [
                                      StatistikBulananChart(data: bulanan),
                                      const SizedBox(height: 16),
                                      Center(child: gauge),
                                    ],
                                  );
                                }

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child:
                                          StatistikBulananChart(data: bulanan),
                                    ),
                                    const SizedBox(width: 14),
                                    gauge,
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TaskoraAnimatedEntrance(
                      index: 1,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Rasio Penyelesaian Tugas',
                                    style: AppTextStyles.cardTitle,
                                  ),
                                ),
                                Text(
                                  'Total ${ringkasan.total}',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final items = [
                                  _RatioBox(
                                    percent:
                                        '${ringkasan.persentaseSelesai.round()}%',
                                    label: 'Selesai',
                                    countText: '${ringkasan.selesai} tugas',
                                    background: AppColors.completedSurface,
                                    foreground: AppColors.completedText,
                                  ),
                                  _RatioBox(
                                    percent:
                                        '${ringkasan.persentaseBelum.round()}%',
                                    label: 'Belum',
                                    countText:
                                        '${ringkasan.belumTerlambat} tugas',
                                    background: AppColors.pendingSurface,
                                    foreground: AppColors.pendingText,
                                  ),
                                  _RatioBox(
                                    percent:
                                        '${ringkasan.persentaseTerlambat.round()}%',
                                    label: 'Terlewati',
                                    countText: '${ringkasan.terlambat} tugas',
                                    background: AppColors.overdueSurface,
                                    foreground: AppColors.overdue,
                                  ),
                                ];

                                if (constraints.maxWidth < 280) {
                                  return Column(
                                    children: [
                                      for (var i = 0; i < items.length; i++) ...[
                                        items[i],
                                        if (i < items.length - 1)
                                          const SizedBox(height: 8),
                                      ],
                                    ],
                                  );
                                }

                                return Row(
                                  children: [
                                    for (var i = 0; i < items.length; i++) ...[
                                      Expanded(child: items[i]),
                                      if (i < items.length - 1)
                                        const SizedBox(width: 10),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TaskoraAnimatedEntrance(
                      index: 2,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ringkasan per Mata Kuliah',
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: 12),
                            if (perMatkul.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'Belum ada mata kuliah yang tercatat.',
                                  style: AppTextStyles.bodySecondary,
                                ),
                              )
                            else
                              Column(
                                children: [
                                  for (var i = 0; i < perMatkul.length; i++) ...[
                                    _CourseStatRow(item: perMatkul[i]),
                                    if (i < perMatkul.length - 1)
                                      const Divider(height: 20),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TaskoraAnimatedEntrance(
                      index: 3,
                      child: _OverdueAlertSection(
                        totalTerlewat: ringkasan.terlambat,
                        daftarTerlewat: tugasTerlewat,
                        onTaskTap: _bukaDetailTugas,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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

class _RatioBox extends StatelessWidget {
  final String percent;
  final String label;
  final String countText;
  final Color background;
  final Color foreground;

  const _RatioBox({
    required this.percent,
    required this.label,
    required this.countText,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final numericPercent = int.tryParse(percent.replaceAll('%', '').trim());
    final valueStyle = AppTextStyles.progressPercent.copyWith(
      fontSize: 22,
      color: foreground,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: numericPercent != null
                ? TaskoraAnimatedCounter(
                    value: numericPercent,
                    suffix: '%',
                    style: valueStyle,
                  )
                : Text(
                    percent,
                    style: valueStyle,
                  ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.statusLabel.copyWith(color: foreground),
          ),
          Text(
            countText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              color: foreground.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseStatRow extends StatelessWidget {
  final RingkasanMataKuliah item;

  const _CourseStatRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final persen = item.persentaseSelesai.round();
    final progress = (item.persentaseSelesai / 100).clamp(0.0, 1.0);
    final duration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.slow,
    );
    final barColor = persen == 100 && item.totalTugas > 0
        ? AppColors.completed
        : AppColors.forest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.mataKuliah.namaMataKuliah,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${item.totalTugas} tugas ($persen%)',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.forest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${item.selesai} selesai • ${item.belumTerlambat} belum selesai • ${item.terlambat} terlewati',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.pillRadius),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: duration,
            curve: TaskoraAnimationConfig.easeOutExpo,
            builder: (context, animatedProgress, _) {
              return LinearProgressIndicator(
                value: animatedProgress,
                minHeight: 6,
                backgroundColor: AppColors.trackNeutral,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OverdueAlertSection extends StatelessWidget {
  final int totalTerlewat;
  final List<Tugas> daftarTerlewat;
  final ValueChanged<Tugas> onTaskTap;

  const _OverdueAlertSection({
    required this.totalTerlewat,
    required this.daftarTerlewat,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    if (totalTerlewat == 0 && daftarTerlewat.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.completedSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.completedText,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tidak ada tugas terlewat',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                  Text(
                    'Seluruh tugas aktif masih berada dalam batas tenggat.',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      color: AppColors.overdueSurface,
      borderColor: AppColors.overdue.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.overdue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.surface,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalTerlewat Tugas Terlewati Tenggat',
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.overdue,
                      ),
                    ),
                    Text(
                      'Segera selesaikan tugas yang melewati batas waktu.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.overdue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (daftarTerlewat.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (var i = 0; i < daftarTerlewat.length; i++) ...[
              _OverdueTaskTile(
                tugas: daftarTerlewat[i],
                onTap: () => onTaskTap(daftarTerlewat[i]),
              ),
              if (i < daftarTerlewat.length - 1) const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _OverdueTaskTile extends StatefulWidget {
  final Tugas tugas;
  final VoidCallback onTap;

  const _OverdueTaskTile({
    required this.tugas,
    required this.onTap,
  });

  @override
  State<_OverdueTaskTile> createState() => _OverdueTaskTileState();
}

class _OverdueTaskTileState extends State<_OverdueTaskTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);

    return Listener(
      onPointerDown: (_) {
        if (mounted) setState(() => _isPressed = true);
      },
      onPointerUp: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      onPointerCancel: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      child: AnimatedScale(
        scale: (_isPressed && !reduceMotion)
            ? TaskoraAnimationConfig.defaultPressScale
            : 1.0,
        duration: TaskoraAnimationConfig.effectiveDuration(
          context,
          TaskoraAnimationConfig.instant,
        ),
        curve: TaskoraAnimationConfig.easeOutExpo,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.tugas.judulTugas,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.tugas.namaMataKuliah ?? 'Mata Kuliah'} • ${DateFormatter.formatTanggalWaktu(widget.tugas.tenggat)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const StatusBadge(
                    status: StatusTugas.terlewat,
                    size: StatusBadgeSize.compact,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}