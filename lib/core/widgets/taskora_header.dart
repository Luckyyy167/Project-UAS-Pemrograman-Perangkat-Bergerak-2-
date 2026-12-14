import 'package:flutter/material.dart';

import '../../views/widgets/liquid_glass_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Header halaman Taskora bernuansa Forest dengan dukungan leading, trailing,
/// subtitle, badge notifikasi, dan slot bagian bawah (mis. OfflineBanner).
class TaskoraHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Widget di sisi kiri judul (mis. tombol kembali, avatar inisial, atau ikon).
  final Widget? leading;

  /// Widget di sisi kanan judul (mis. OfflineBanner ringkas atau aksi).
  final Widget? trailing;

  /// Menampilkan tombol lonceng notifikasi bila [onNotificationTap] diberikan.
  final VoidCallback? onNotificationTap;

  /// Jumlah notifikasi belum dibaca untuk menampilkan titik indikator.
  final int unreadNotificationCount;

  /// Slot konten tambahan di bawah baris utama header (mis. [OfflineBanner]).
  final Widget? bottom;

  final EdgeInsetsGeometry padding;

  const TaskoraHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onNotificationTap,
    this.unreadNotificationCount = 0,
    this.bottom,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 18),
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      width: double.infinity,
      customBorderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      tintColor: AppColors.forest,
      fillAlphaTop: 0.72,
      fillAlphaBottom: 0.54,
      blurSigma: 4.0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sectionHeading.copyWith(
                            color: AppColors.onForest,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.onForest.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                  if (onNotificationTap != null) ...[
                    const SizedBox(width: 10),
                    _NotificationBellButton(
                      onTap: onNotificationTap!,
                      hasUnread: unreadNotificationCount > 0,
                    ),
                  ],
                ],
              ),
              if (bottom != null) ...[
                const SizedBox(height: 14),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool hasUnread;

  const _NotificationBellButton({
    required this.onTap,
    required this.hasUnread,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.forest,
                size: 22,
              ),
              if (hasUnread)
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.overdue,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1.2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
