import 'package:flutter/material.dart';

import '../../models/tugas.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Ukuran tampilan [StatusBadge].
enum StatusBadgeSize {
  compact,
  regular,
}

/// Pill badge reusable untuk menampilkan status tugas menggunakan [StatusTugas].
class StatusBadge extends StatelessWidget {
  final StatusTugas status;

  /// Teks opsional bila konteks UI membutuhkan label khusus.
  final String? customLabel;

  /// Ukuran badge (compact atau regular).
  final StatusBadgeSize size;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.size = StatusBadgeSize.regular,
  });

  @override
  Widget build(BuildContext context) {
    final config = _resolveConfig();
    final isCompact = size == StatusBadgeSize.compact;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 12,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: config.background,
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: isCompact ? 13 : 15,
            color: config.foreground,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              customLabel ?? config.defaultLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.statusLabel.copyWith(
                fontSize: isCompact ? 11.5 : 12.5,
                color: config.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _BadgeStyle _resolveConfig() {
    return switch (status) {
      StatusTugas.terlewat => const _BadgeStyle(
          defaultLabel: 'Terlewati Tenggat',
          background: AppColors.overdue,
          foreground: AppColors.surface,
          icon: Icons.warning_amber_rounded,
        ),
      StatusTugas.belumSelesai => const _BadgeStyle(
          defaultLabel: 'Belum Selesai',
          background: AppColors.pendingSurface,
          foreground: AppColors.pendingText,
          icon: Icons.schedule_rounded,
        ),
      StatusTugas.selesai => const _BadgeStyle(
          defaultLabel: 'Selesai',
          background: AppColors.completedSurface,
          foreground: AppColors.completedText,
          icon: Icons.check_circle_outline_rounded,
        ),
    };
  }
}

class _BadgeStyle {
  final String defaultLabel;
  final Color background;
  final Color foreground;
  final IconData icon;

  const _BadgeStyle({
    required this.defaultLabel,
    required this.background,
    required this.foreground,
    required this.icon,
  });
}
