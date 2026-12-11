import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/tugas.dart';

/// Bagian daftar tugas prioritas / mendekati tenggat pada Dashboard Beranda.
class UrgentTaskSection extends StatelessWidget {
  final List<Tugas> daftarTugas;
  final int maxItems;
  final ValueChanged<Tugas>? onTaskTap;
  final VoidCallback? onViewAllTap;
  final VoidCallback? onAddTaskTap;
  final String emptyTitle;
  final String emptySubtitle;

  const UrgentTaskSection({
    super.key,
    required this.daftarTugas,
    this.maxItems = 4,
    this.onTaskTap,
    this.onViewAllTap,
    this.onAddTaskTap,
    this.emptyTitle = 'Belum ada tugas urgent',
    this.emptySubtitle =
        'Tambahkan tugas kuliah agar jadwal dan tenggat dapat dipantau.',
  });

  @override
  Widget build(BuildContext context) {
    final visibleTasks = daftarTugas.take(maxItems).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tugas Urgent',
                style: AppTextStyles.sectionHeading,
              ),
            ),
            if (onViewAllTap != null)
              AppButton(
                label: 'Lihat Semua',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                height: 44,
                onPressed: onViewAllTap,
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (visibleTasks.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.task_alt_rounded,
                  size: 36,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 10),
                Text(
                  emptyTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  emptySubtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySecondary,
                ),
                if (onAddTaskTap != null) ...[
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Tambah Tugas',
                    icon: Icons.add_rounded,
                    isFullWidth: false,
                    onPressed: onAddTaskTap,
                  ),
                ],
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < visibleTasks.length; i++) ...[
                _UrgentTaskCard(
                  tugas: visibleTasks[i],
                  onTap: onTaskTap != null
                      ? () => onTaskTap!(visibleTasks[i])
                      : null,
                ),
                if (i < visibleTasks.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }
}

class _UrgentTaskCard extends StatelessWidget {
  final Tugas tugas;
  final VoidCallback? onTap;

  const _UrgentTaskCard({
    required this.tugas,
    this.onTap,
  });

  String _relativeInfo(DateTime sekarang) {
    if (tugas.selesai) {
      return 'Terkumpul';
    }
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
    final sekarang = DateTime.now();
    final status = tugas.statusDinamis(sekarang);
    final infoWaktu = _relativeInfo(sekarang);
    final mataKuliah = tugas.namaMataKuliah ?? 'Mata Kuliah';
    final infoColor = switch (status) {
      StatusTugas.terlewat => AppColors.overdue,
      StatusTugas.belumSelesai => AppColors.textSecondary,
      StatusTugas.selesai => AppColors.completedText,
    };

    final tanggalLabel = tugas.selesai && tugas.selesaiPada != null
        ? 'Selesai: ${DateFormatter.formatTanggal(tugas.selesaiPada!)}'
        : 'Tenggat: ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}';

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                status: status,
                size: StatusBadgeSize.compact,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  infoWaktu,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.statusLabel.copyWith(color: infoColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            mataKuliah,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 3),
          Text(
            tugas.judulTugas,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(
              decoration:
                  tugas.selesai ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          const SizedBox(height: 10),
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
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
