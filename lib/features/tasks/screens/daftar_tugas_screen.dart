import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/animations/taskora_page_route.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/taskora_bottom_navigation.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/mata_kuliah.dart';
import '../../../models/tugas.dart';
import '../../../repositories/tugas_repository.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import '../../calendar/screens/kalender_tenggat_screen.dart';
import 'detail_tugas_screen.dart';
import 'tambah_tugas_screen.dart';

/// Halaman Daftar Tugas & Filter Taskora yang terhubung dengan SQLite melalui [TugasViewModel].
class DaftarTugasScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final ValueChanged<Tugas>? onTaskTap;
  final VoidCallback? onAddTaskTap;
  final bool showBottomNavigation;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavTap;

  const DaftarTugasScreen({
    super.key,
    this.onNotificationTap,
    this.onTaskTap,
    this.onAddTaskTap,
    this.showBottomNavigation = false,
    this.bottomNavIndex = 1,
    this.onBottomNavTap,
  });

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tugasVM = context.read<TugasViewModel>();
      _searchController.text = tugasVM.keyword;
      if (!tugasVM.kecualikanTerlambatPadaBelumSelesai) {
        tugasVM.setFilter(kecualikanTerlambatPadaBelumSelesai: true);
      } else if (tugasVM.tugas.isEmpty && !tugasVM.isLoading) {
        tugasVM.loadTugas();
      }
      _maybeRead<MataKuliahViewModel>(context)?.loadMataKuliah();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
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

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        context.read<TugasViewModel>().setSearchKeyword(value);
      }
    });
  }

  Future<void> _bukaTambahTugas() async {
    if (widget.onAddTaskTap != null) {
      widget.onAddTaskTap!();
      return;
    }
    await Navigator.of(context).push<bool>(
      TaskoraPageRoute(builder: (_) => const TambahTugasScreen()),
    );
  }

  Future<void> _bukaDetailTugas(Tugas tugas) async {
    if (widget.onTaskTap != null) {
      widget.onTaskTap!(tugas);
      return;
    }
    await Navigator.of(context).push<bool>(
      TaskoraPageRoute(builder: (_) => DetailTugasScreen(tugas: tugas)),
    );
  }

  Future<void> _toggleTaskStatus(Tugas tugas) async {
    final tugasVM = context.read<TugasViewModel>();
    final mkVM = _maybeRead<MataKuliahViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    final ok = await tugasVM.toggleStatusTugas(tugas);
    if (!mounted || !ok) return;
    await mkVM?.loadMataKuliah();
    await pengingatVM?.loadPengingat();
  }

  String _relativeDeadlineLabel(Tugas tugas, DateTime sekarang) {
    if (tugas.selesai) return 'Terkumpul';
    final selisih = tugas.sisaWaktu(sekarang);
    if (selisih.isNegative) {
      final hari = (-selisih.inHours / 24).ceil().clamp(1, 999);
      return 'Terlambat $hari Hari';
    }
    if (selisih.inHours < 24) {
      final jam = selisih.inHours.clamp(1, 23);
      return '$jam Jam Lagi';
    }
    final hari = (selisih.inHours / 24).ceil();
    return '$hari Hari Lagi';
  }

  @override
  Widget build(BuildContext context) {
    final tugasVM = context.watch<TugasViewModel>();
    final mkVM = _maybeWatch<MataKuliahViewModel>(context);
    final pengingatVM = _maybeWatch<PengingatViewModel>(context);

    final daftarMk = mkVM?.mataKuliah ?? const <MataKuliah>[];
    final daftarTugas = tugasVM.daftarTugas;

    final adaFilterAktif = tugasVM.keyword.trim().isNotEmpty ||
        tugasVM.selectedMataKuliahId != null ||
        tugasVM.filterStatus != FilterStatusTugas.semua;

    final filterStateKey = ValueKey(
      '${tugasVM.filterStatus.name}_${tugasVM.selectedMataKuliahId}_${tugasVM.urutan.name}_${daftarTugas.isEmpty}',
    );
    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Daftar Tugas',
            subtitle: '${tugasVM.ringkasan.total} tugas tersimpan offline',
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: AppColors.onLime,
                size: 22,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Kalender Tenggat',
              onPressed: () {
                Navigator.of(context).push(
                  TaskoraPageRoute(
                    builder: (_) => const KalenderTenggatScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.onForest,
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
                final mkRefresh = _maybeRead<MataKuliahViewModel>(context);
                await tugasVM.loadTugas();
                await mkRefresh?.loadMataKuliah();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  MediaQuery.of(context).padding.bottom + 156,
                ),
                children: [
                  TaskoraAnimatedEntrance(
                    index: 0,
                    slideBegin: const Offset(0, 0.03),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {});
                        _onSearchChanged(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari tugas atau mata kuliah...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Bersihkan pencarian',
                                onPressed: () {
                                  _searchController.clear();
                                  _searchDebounce?.cancel();
                                  tugasVM.setSearchKeyword('');
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TaskoraAnimatedEntrance(
                    index: 1,
                    slideBegin: const Offset(0, 0.03),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final sortDropdown = _buildSortDropdown(tugasVM);
                        final courseDropdown =
                            _buildCourseDropdown(tugasVM, daftarMk);

                        if (constraints.maxWidth < 310) {
                          return Column(
                            children: [
                              sortDropdown,
                              const SizedBox(height: 10),
                              courseDropdown,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: sortDropdown),
                            const SizedBox(width: 10),
                            Expanded(child: courseDropdown),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  TaskoraAnimatedEntrance(
                    index: 2,
                    slideBegin: const Offset(0, 0.03),
                    child: _buildStatusFilterChips(tugasVM),
                  ),
                  const SizedBox(height: 16),
                  if (tugasVM.isLoading && daftarTugas.isEmpty)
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
                              onPressed: tugasVM.loadTugas,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    AnimatedSwitcher(
                      duration: switchDuration,
                      switchInCurve: TaskoraAnimationConfig.easeOutExpo,
                      switchOutCurve: Curves.easeInCubic,
                      child: daftarTugas.isEmpty
                          ? TaskoraAnimatedEntrance(
                              key: ValueKey('empty_$filterStateKey'),
                              index: 0,
                              scaleBegin: 0.96,
                              child: AppCard(
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.search_off_rounded,
                                      size: 40,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      adaFilterAktif
                                          ? 'Tugas tidak ditemukan'
                                          : 'Belum ada tugas kuliah',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.cardTitle,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      adaFilterAktif
                                          ? 'Coba ubah kata kunci pencarian atau filter tugas.'
                                          : 'Tekan tombol + untuk menambahkan tugas baru.',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodySecondary,
                                    ),
                                    const SizedBox(height: 14),
                                    AppButton(
                                      label: adaFilterAktif
                                          ? 'Reset Filter'
                                          : 'Tambah Tugas',
                                      icon: adaFilterAktif
                                          ? Icons.refresh_rounded
                                          : Icons.add_rounded,
                                      isFullWidth: false,
                                      onPressed: adaFilterAktif
                                          ? () {
                                              _searchController.clear();
                                              _searchDebounce?.cancel();
                                              tugasVM.resetFilter();
                                              setState(() {});
                                            }
                                          : _bukaTambahTugas,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              key: filterStateKey,
                              children: [
                                for (var i = 0; i < daftarTugas.length; i++) ...[
                                  TaskoraAnimatedEntrance(
                                    key: ValueKey(
                                      'task_${daftarTugas[i].id ?? i}',
                                    ),
                                    index: i,
                                    child: _TaskListItemCard(
                                      tugas: daftarTugas[i],
                                      relativeLabel: _relativeDeadlineLabel(
                                        daftarTugas[i],
                                        DateTime.now(),
                                      ),
                                      onTap: () =>
                                          _bukaDetailTugas(daftarTugas[i]),
                                      onToggleStatus: () =>
                                          _toggleTaskStatus(daftarTugas[i]),
                                    ),
                                  ),
                                  if (i < daftarTugas.length - 1)
                                    const SizedBox(height: 12),
                                ],
                              ],
                            ),
                    ),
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
          heroTag: 'fab_daftar_tugas',
          onPressed: _bukaTambahTugas,
          tooltip: 'Tambah Tugas',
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

  Widget _buildSortDropdown(TugasViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Urutkan', style: AppTextStyles.caption),
        const SizedBox(height: 6),
        DropdownButtonFormField<UrutanTugas>(
          initialValue: vm.urutan,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: const [
            DropdownMenuItem(
              value: UrutanTugas.tenggatTerdekat,
              child: Text('Tenggat Terdekat', overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: UrutanTugas.tenggatTerjauh,
              child: Text('Tenggat Terjauh', overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: UrutanTugas.judulAsc,
              child: Text('Judul A-Z', overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: UrutanTugas.terbaru,
              child: Text('Terbaru', overflow: TextOverflow.ellipsis),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              vm.setUrutan(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildCourseDropdown(TugasViewModel vm, List<MataKuliah> daftarMk) {
    final selectedId = daftarMk.any((m) => m.id == vm.selectedMataKuliahId)
        ? vm.selectedMataKuliahId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mata Kuliah', style: AppTextStyles.caption),
        const SizedBox(height: 6),
        DropdownButtonFormField<int?>(
          initialValue: selectedId,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Semua', overflow: TextOverflow.ellipsis),
            ),
            ...daftarMk.map(
              (mk) => DropdownMenuItem<int?>(
                value: mk.id,
                child: Text(
                  mk.namaMataKuliah,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: (value) {
            vm.setFilter(ubahMataKuliah: true, mataKuliahId: value);
          },
        ),
      ],
    );
  }

  Widget _buildStatusFilterChips(TugasViewModel vm) {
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
              selected: vm.filterStatus == opsi[i].$1,
              showCheckmark: false,
              selectedColor: AppColors.forest,
              backgroundColor: Colors.white.withValues(alpha: 0.62),
              labelStyle: AppTextStyles.chipLabel.copyWith(
                color: vm.filterStatus == opsi[i].$1
                    ? AppColors.onForest
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: vm.filterStatus == opsi[i].$1
                    ? AppColors.forest
                    : AppColors.border,
              ),
              onSelected: (_) {
                vm.setFilter(
                  status: opsi[i].$1,
                  kecualikanTerlambatPadaBelumSelesai: true,
                );
              },
            ),
            if (i < opsi.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _TaskListItemCard extends StatelessWidget {
  final Tugas tugas;
  final String relativeLabel;
  final VoidCallback onTap;
  final VoidCallback onToggleStatus;

  const _TaskListItemCard({
    required this.tugas,
    required this.relativeLabel,
    required this.onTap,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final status = tugas.statusDinamis();
    final infoColor = switch (status) {
      StatusTugas.terlewat => AppColors.overdue,
      StatusTugas.belumSelesai => AppColors.textSecondary,
      StatusTugas.selesai => AppColors.completedText,
    };

    final tanggalLabel = tugas.selesai && tugas.selesaiPada != null
        ? 'Selesai: ${DateFormatter.formatTanggal(tugas.selesaiPada!)}'
        : 'Tenggat: ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}';

    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return AppCard(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: tugas.selesai ? 0.86 : 1.0,
        duration: switchDuration,
        curve: Curves.easeOutCubic,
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
                        tugas.namaMataKuliah ?? 'Mata Kuliah',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: switchDuration,
                        style: AppTextStyles.cardTitle.copyWith(
                          decoration: tugas.selesai
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        child: Text(
                          tugas.judulTugas,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: AnimatedScale(
                    scale: tugas.selesai ? 1.06 : 1.0,
                    duration: switchDuration,
                    curve: TaskoraAnimationConfig.springCurve,
                    child: Checkbox(
                      value: tugas.selesai,
                      activeColor: AppColors.forest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (_) => onToggleStatus(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tanggalLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                AnimatedSwitcher(
                  duration: switchDuration,
                  child: KeyedSubtree(
                    key: ValueKey(status),
                    child: StatusBadge(
                      status: status,
                      size: StatusBadgeSize.compact,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: switchDuration,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          ...previousChildren,
                          ?currentChild,
                        ],
                      );
                    },
                    child: Text(
                      relativeLabel,
                      key: ValueKey('$status-$relativeLabel'),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTextStyles.statusLabel.copyWith(color: infoColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}