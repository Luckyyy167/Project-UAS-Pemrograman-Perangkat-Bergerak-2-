import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/tugas.dart';

/// Kartu item notifikasi pengingat tugas dengan pembeda visual dibaca / belum dibaca.
class NotificationItemCard extends StatelessWidget {
  final Tugas tugas;
  final KategoriPengingatTugas kategori;
  final int jamSebelum;
  final VoidCallback onTap;

  const NotificationItemCard({
    super.key,
    required this.tugas,
    required this.kategori,
    required this.jamSebelum,
    required this.onTap,
  });

  bool get _isUnread =>
      !tugas.notifikasiDibaca &&
      (kategori == KategoriPengingatTugas.terlewatiTenggat ||
          kategori == KategoriPengingatTugas.pengingatH1);

  @override
  Widget build(BuildContext context) {
    final config = _resolveConfig();
    final matkul = tugas.namaMataKuliah ?? 'Mata Kuliah';
    final tanggalSingkat = DateFormatter.formatTanggal(tugas.tenggat);

    return AppCard(
      onTap: onTap,
      borderColor: _isUnread
          ? AppColors.forest.withValues(alpha: 0.35)
          : AppColors.border,
      color: _isUnread ? AppColors.surface : AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: config.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              config.icon,
              color: config.iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        config.groupLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.statusLabel.copyWith(
                          color: config.labelColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_isUnread)
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.overdue,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      Text(
                        tanggalSingkat,
                        style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tugas.judulTugas,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: _isUnread ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  config.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySecondary.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      status: tugas.statusDinamis(),
                      size: StatusBadgeSize.compact,
                    ),
                    Text(
                      matkul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _NotificationStyle _resolveConfig() {
    final tenggatFormatted = DateFormatter.formatTanggalWaktu(tugas.tenggat);
    final matkul = tugas.namaMataKuliah ?? 'mata kuliah';

    return switch (kategori) {
      KategoriPengingatTugas.terlewatiTenggat => _NotificationStyle(
          groupLabel: 'Terlewati Tenggat',
          labelColor: AppColors.overdue,
          icon: Icons.warning_amber_rounded,
          iconBackground: AppColors.overdue,
          iconColor: AppColors.surface,
          description: 'Batas waktu terlewat ($tenggatFormatted).',
        ),
      KategoriPengingatTugas.pengingatH1 => _NotificationStyle(
          groupLabel: 'Pengingat H-1',
          labelColor: AppColors.pendingText,
          icon: Icons.schedule_rounded,
          iconBackground: AppColors.pendingSurface,
          iconColor: AppColors.pendingText,
          description:
              'Jatuh tempo pada $tenggatFormatted untuk $matkul.',
        ),
      KategoriPengingatTugas.terjadwal => _NotificationStyle(
          groupLabel: 'Terjadwal',
          labelColor: AppColors.forest,
          icon: Icons.alarm_on_rounded,
          iconBackground: AppColors.lime,
          iconColor: AppColors.onLime,
          description:
              'Pengingat lokal dijadwalkan $jamSebelum jam sebelum tenggat ($tenggatFormatted).',
        ),
      KategoriPengingatTugas.selesai => _NotificationStyle(
          groupLabel: 'Selesai',
          labelColor: AppColors.completedText,
          icon: Icons.check_circle_outline_rounded,
          iconBackground: AppColors.completedSurface,
          iconColor: AppColors.completedText,
          description: 'Tugas $matkul telah ditandai selesai.',
        ),
    };
  }
}

class _NotificationStyle {
  final String groupLabel;
  final Color labelColor;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String description;

  const _NotificationStyle({
    required this.groupLabel,
    required this.labelColor,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.description,
  });
}
