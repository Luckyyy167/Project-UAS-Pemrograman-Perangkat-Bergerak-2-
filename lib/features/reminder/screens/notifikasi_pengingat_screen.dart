import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../tasks/screens/detail_tugas_screen.dart';
import '../widgets/notification_item_card.dart';

/// Halaman Notifikasi Pengingat Taskora yang menampilkan pengelompokan
/// tugas terlewat, pengingat H-1, terjadwal, dan selesai, beserta pengaturan H-1.
class NotifikasiPengingatScreen extends StatefulWidget {
  final ValueChanged<Tugas>? onTaskTap;

  const NotifikasiPengingatScreen({
    super.key,
    this.onTaskTap,
  });

  @override
  State<NotifikasiPengingatScreen> createState() =>
      _NotifikasiPengingatScreenState();
}

class _NotifikasiPengingatScreenState extends State<NotifikasiPengingatScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PengingatViewModel>().loadPengingat();
    });
  }

  Future<void> _tandaiSemuaDibaca() async {
    final vm = context.read<PengingatViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final berhasil = await vm.tandaiSemuaDibaca();
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? 'Semua notifikasi ditandai sudah dibaca.'
              : (vm.error ?? 'Gagal memperbarui status notifikasi.'),
        ),
        backgroundColor: berhasil ? AppColors.completed : AppColors.overdue,
      ),
    );
  }

  Future<void> _togglePengingatOtomatis(bool aktif) async {
    final vm = context.read<PengingatViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final berhasil = await vm.setPengingatOtomatisAktif(aktif);
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? (aktif
                  ? 'Pengingat otomatis H-1 diaktifkan.'
                  : 'Pengingat otomatis H-1 dinonaktifkan.')
              : (vm.error ?? 'Gagal memperbarui pengaturan pengingat.'),
        ),
        backgroundColor: berhasil ? AppColors.completed : AppColors.overdue,
      ),
    );
  }

  Future<void> _bukaDetailTugas(Tugas tugas) async {
    final vm = context.read<PengingatViewModel>();
    final navigator = Navigator.of(context);

    if (tugas.id != null && !tugas.notifikasiDibaca) {
      await vm.tandaiDibaca(tugas.id!);
    }
    if (!mounted) return;

    if (widget.onTaskTap != null) {
      widget.onTaskTap!(tugas);
      return;
    }

    await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => DetailTugasScreen(tugas: tugas)),
    );
    if (mounted) {
      await vm.loadPengingat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PengingatViewModel>();
    final data = vm.data;
    final pengaturan = data.pengaturan;
    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Notifikasi Pengingat',
            subtitle: 'Pengingat tenggat lokal (Offline)',
            leading: _HeaderBackButton(
              onTap: () => Navigator.of(context).pop(),
            ),
            trailing: AnimatedSwitcher(
              duration: switchDuration,
              child: data.jumlahBelumDibaca > 0
                  ? Material(
                      key: const ValueKey('mark_all_read_btn'),
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                      child: InkWell(
                        onTap: _tandaiSemuaDibaca,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Text(
                            'Tandai Dibaca',
                            style: AppTextStyles.statusLabel.copyWith(
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      ),
                    )
                  : const OfflineBanner(
                      key: ValueKey('offline_compact_badge'),
                      compact: true,
                      message: 'Offline',
                    ),
            ),
            bottom: const OfflineBanner(),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.forest,
              onRefresh: vm.loadPengingat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  TaskoraAnimatedEntrance(
                    index: 0,
                    child: AppCard(
                      color: AppColors.offlineBanner,
                      borderColor: AppColors.offlineBanner,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.onOfflineBanner,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pengingat Otomatis H-1 Aktif',
                                  style: AppTextStyles.cardTitle.copyWith(
                                    fontSize: 15,
                                    color: AppColors.onOfflineBanner,
                                  ),
                                ),
                                Text(
                                  'Tampilkan pengingat ${pengaturan.jamSebelum} jam sebelum tenggat',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.onOfflineBanner
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: pengaturan.pengingatAktif,
                            activeThumbColor: AppColors.surface,
                            activeTrackColor: AppColors.forest,
                            onChanged: _togglePengingatOtomatis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (vm.isLoading && data.totalItem == 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forest,
                        ),
                      ),
                    )
                  else if (vm.error != null)
                    TaskoraAnimatedEntrance(
                      index: 1,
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
                              vm.error!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body,
                            ),
                            const SizedBox(height: 12),
                            AppButton(
                              label: 'Coba Lagi',
                              isFullWidth: false,
                              onPressed: vm.loadPengingat,
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (data.totalItem == 0)
                    TaskoraAnimatedEntrance(
                      index: 1,
                      scaleBegin: 0.97,
                      child: AppCard(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 40,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Belum ada notifikasi pengingat',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tambahkan tugas kuliah agar pengingat tenggat tampil di sini.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    _NotificationGroupSection(
                      groupIndex: 1,
                      title: 'Terlewat',
                      items: data.terlewatiTenggat,
                      kategori: KategoriPengingatTugas.terlewatiTenggat,
                      jamSebelum: pengaturan.jamSebelum,
                      onItemTap: _bukaDetailTugas,
                    ),
                    _NotificationGroupSection(
                      groupIndex: 2,
                      title: 'Pengingat H-1',
                      items: data.mendekatiTenggat,
                      kategori: KategoriPengingatTugas.pengingatH1,
                      jamSebelum: pengaturan.jamSebelum,
                      onItemTap: _bukaDetailTugas,
                    ),
                    _NotificationGroupSection(
                      groupIndex: 3,
                      title: 'Tenggat Terjadwal',
                      items: data.terjadwal,
                      kategori: KategoriPengingatTugas.terjadwal,
                      jamSebelum: pengaturan.jamSebelum,
                      onItemTap: _bukaDetailTugas,
                    ),
                    _NotificationGroupSection(
                      groupIndex: 4,
                      title: 'Selesai',
                      items: data.selesai,
                      kategori: KategoriPengingatTugas.selesai,
                      jamSebelum: pengaturan.jamSebelum,
                      onItemTap: _bukaDetailTugas,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _HeaderBackButton({required this.onTap});

  @override
  State<_HeaderBackButton> createState() => _HeaderBackButtonState();
}

class _HeaderBackButtonState extends State<_HeaderBackButton> {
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
          shape: const CircleBorder(),
          child: InkWell(
            onTap: widget.onTap,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.forest,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationGroupSection extends StatelessWidget {
  final int groupIndex;
  final String title;
  final List<Tugas> items;
  final KategoriPengingatTugas kategori;
  final int jamSebelum;
  final ValueChanged<Tugas> onItemTap;

  const _NotificationGroupSection({
    this.groupIndex = 0,
    required this.title,
    required this.items,
    required this.kategori,
    required this.jamSebelum,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TaskoraAnimatedEntrance(
            index: groupIndex,
            slideBegin: const Offset(0, 0.03),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.cardTitle,
                  ),
                ),
                Text(
                  '${items.length}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < items.length; i++) ...[
            TaskoraAnimatedEntrance(
              key: ValueKey('notif_${kategori.name}_${items[i].id ?? i}'),
              index: groupIndex + i + 1,
              child: NotificationItemCard(
                tugas: items[i],
                kategori: kategori,
                jamSebelum: jamSebelum,
                onTap: () => onItemTap(items[i]),
              ),
            ),
            if (i < items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}