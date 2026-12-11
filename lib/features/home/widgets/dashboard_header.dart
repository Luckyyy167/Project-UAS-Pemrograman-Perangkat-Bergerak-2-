import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../core/widgets/taskora_logo.dart';
import '../../../models/mahasiswa.dart';

/// Header Dashboard Beranda yang menampilkan identitas Taskora,
/// sapaan mahasiswa, status offline, dan tombol notifikasi.
class DashboardHeader extends StatelessWidget {
  final Mahasiswa? profil;
  final int unreadNotificationCount;
  final VoidCallback? onNotificationTap;

  const DashboardHeader({
    super.key,
    required this.profil,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final nama = (profil != null && profil!.nama.trim().isNotEmpty)
        ? profil!.nama.trim()
        : 'Mahasiswa';
    final nim = profil?.nim.trim() ?? '';
    final kampus = profil?.namaKampus.trim() ?? '';

    final subtitleParts = <String>[
      if (nim.isNotEmpty) 'NIM: $nim',
      if (kampus.isNotEmpty) kampus,
    ];
    final subtitle = subtitleParts.isEmpty
        ? 'Kelola tugas kuliah secara offline'
        : subtitleParts.join(' • ');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactScreen = constraints.maxWidth < 360;

        return TaskoraHeader(
          title: 'Halo, $nama!',
          subtitle: subtitle,
          leading: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.lime,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              profil?.inisial ?? 'M',
              style: AppTextStyles.cardTitle.copyWith(
                color: AppColors.onLime,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          trailing: isCompactScreen
              ? null
              : Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const TaskoraLogo(
                    size: TaskoraLogoSize.compact,
                    horizontal: true,
                    wordmarkColor: AppColors.onForest,
                  ),
                ),
          onNotificationTap: onNotificationTap,
          unreadNotificationCount: unreadNotificationCount,
          bottom: const OfflineBanner(),
        );
      },
    );
  }
}
