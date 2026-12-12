import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import 'tambah_tugas_screen.dart';

/// Halaman Detail Tugas yang menampilkan informasi lengkap, status pengingat lokal,
/// ubah status, edit tugas, dan hapus tugas dengan konfirmasi.
class DetailTugasScreen extends StatelessWidget {
  final Tugas tugas;

  const DetailTugasScreen({
    super.key,
    required this.tugas,
  });

  Tugas _resolveCurrentTask(TugasViewModel vm) {
    if (tugas.id == null) return tugas;
    for (final item in vm.tugas) {
      if (item.id == tugas.id) {
        return item;
      }
    }
    return tugas;
  }

  T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  String _relativeDeadlineLabel(Tugas item, DateTime sekarang) {
    if (item.selesai) return 'Terkumpul';
    final selisih = item.sisaWaktu(sekarang);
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

  String _formatJam(DateTime date) {
    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');
    return '$jam:$menit WIB';
  }

  Future<void> _toggleSelesai(BuildContext context, Tugas item) async {
    final vm = context.read<TugasViewModel>();
    final mkVM = _maybeRead<MataKuliahViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await vm.toggleStatusTugas(item);
    if (!context.mounted) return;
    if (ok) {
      await mkVM?.loadMataKuliah();
      await pengingatVM?.loadPengingat();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            !item.selesai
                ? 'Tugas ditandai selesai.'
                : 'Tugas dikembalikan ke belum selesai.',
          ),
          backgroundColor: AppColors.completed,
        ),
      );
    }
  }

  Future<void> _bukaEditTugas(BuildContext context, Tugas item) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahTugasScreen(tugasAwal: item),
      ),
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context, Tugas item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          backgroundColor: AppColors.surface,
          title: const Text('Hapus Tugas'),
          content: Text(
            'Yakin ingin menghapus tugas "${item.judulTugas}"?',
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

    if (konfirmasi != true || !context.mounted || item.id == null) return;

    final vm = context.read<TugasViewModel>();
    final mkVM = _maybeRead<MataKuliahViewModel>(context);
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await vm.hapusTugas(item.id!);
    if (!context.mounted) return;

    if (ok) {
      await mkVM?.loadMataKuliah();
      await pengingatVM?.loadPengingat();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil dihapus.'),
          backgroundColor: AppColors.completed,
        ),
      );
      navigator.pop(true);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage ?? 'Gagal menghapus tugas.'),
          backgroundColor: AppColors.overdue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final item = _resolveCurrentTask(vm);
    final sekarang = DateTime.now();
    final status = item.statusDinamis(sekarang);
    final relatif = _relativeDeadlineLabel(item, sekarang);
    final infoColor = switch (status) {
      StatusTugas.terlewat => AppColors.overdue,
      StatusTugas.belumSelesai => AppColors.textSecondary,
      StatusTugas.selesai => AppColors.completedText,
    };

    final labelMatkul = [
      item.namaMataKuliah ?? 'Mata Kuliah',
      if (item.kodeMataKuliah != null && item.kodeMataKuliah!.isNotEmpty)
        item.kodeMataKuliah!,
    ].join(' • ');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Detail Tugas',
            leading: Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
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
            trailing: const OfflineBanner(
              compact: true,
              message: 'Offline',
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(status: status),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              relatif,
                              textAlign: TextAlign.end,
                              style: AppTextStyles.statusLabel.copyWith(
                                color: infoColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(labelMatkul, style: AppTextStyles.caption),
                      const SizedBox(height: 4),
                      Text(
                        item.judulTugas,
                        style: AppTextStyles.pageTitle.copyWith(fontSize: 21),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoTileBox(
                              icon: Icons.calendar_today_outlined,
                              label: 'Tanggal',
                              value: DateFormatter.formatTanggal(item.tenggat),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoTileBox(
                              icon: Icons.access_time_rounded,
                              label: 'Batas Jam',
                              value: _formatJam(item.tenggat),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deskripsi & Instruksi',
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.deskripsi.trim().isNotEmpty
                            ? item.deskripsi.trim()
                            : 'Tidak ada catatan atau instruksi tambahan.',
                        style: item.deskripsi.trim().isNotEmpty
                            ? AppTextStyles.body
                            : AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.lime,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.notifications_active_outlined,
                          color: AppColors.onLime,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengingat Lokal (H-1)',
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'Notifikasi perangkat sebelum tenggat',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: item.pengingatAktif,
                        activeThumbColor: AppColors.surface,
                        activeTrackColor: AppColors.forest,
                        onChanged: item.id == null
                            ? null
                            : (val) async {
                                await vm.setPengingatTugas(item.id!, val);
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: item.selesai
                        ? 'Tandai Belum Selesai'
                        : 'Tandai Selesai',
                    icon: item.selesai
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline_rounded,
                    isLoading: vm.isLoading,
                    onPressed: item.id == null
                        ? null
                        : () => _toggleSelesai(context, item),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Edit Tugas',
                          icon: Icons.edit_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _bukaEditTugas(context, item),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'Hapus Tugas',
                          icon: Icons.delete_outline_rounded,
                          variant: AppButtonVariant.outlined,
                          isDestructive: true,
                          onPressed: item.id == null
                              ? null
                              : () => _konfirmasiHapus(context, item),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTileBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTileBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.forest),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
