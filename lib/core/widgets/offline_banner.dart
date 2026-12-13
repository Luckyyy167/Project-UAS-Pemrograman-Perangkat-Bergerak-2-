import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Banner indikator mode offline lokal Taskora.
class OfflineBanner extends StatelessWidget {
  /// Mengontrol apakah banner ditampilkan atau disembunyikan.
  final bool visible;

  /// Pesan utama status offline.
  final String message;

  /// Keterangan tambahan di sisi kanan pada mode penuh.
  final String? trailingText;

  /// Mode ringkas berbentuk pill untuk header halaman sekunder.
  final bool compact;

  const OfflineBanner({
    super.key,
    this.visible = true,
    this.message = 'Mode Offline',
    this.trailingText = '100% Aman',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return const SizedBox.shrink();
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.24),
          borderRadius: BorderRadius.circular(AppTheme.pillRadius),
          border: Border.all(
            color: AppColors.lime.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 14,
              color: AppColors.onOfflineBanner,
            ),
            const SizedBox(width: 5),
            Text(
              message,
              style: AppTextStyles.statusLabel.copyWith(
                fontSize: 12,
                color: AppColors.onOfflineBanner,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.lime.withValues(alpha: 0.50),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: AppColors.onOfflineBanner,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.chipLabel.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.onOfflineBanner,
              ),
            ),
          ),
          if (trailingText != null && trailingText!.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              trailingText!,
              style: AppTextStyles.statusLabel.copyWith(
                color: AppColors.onOfflineBanner,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
