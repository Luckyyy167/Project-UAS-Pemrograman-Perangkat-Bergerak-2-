import 'package:flutter/material.dart';

import '../../views/widgets/liquid_glass_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Kartu reusable standar Taskora dengan sudut 16 px, padding 16 px,
/// latar putih, dan bayangan lembut.
class AppCard extends StatelessWidget {
  final Widget child;

  /// Margin luar kartu.
  final EdgeInsetsGeometry? margin;

  /// Padding dalam kartu. Default 16 px di semua sisi.
  final EdgeInsetsGeometry padding;

  /// Warna latar kartu. Default [AppColors.surface].
  final Color color;

  /// Warna garis tepi kartu. Default [AppColors.border].
  final Color borderColor;

  /// Radius sudut kartu. Default 16 px.
  final double borderRadius;

  /// Menampilkan bayangan lembut bila > 0.
  final double elevation;

  /// Aksi saat kartu ditekan (opsional).
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.margin,
    this.padding = const EdgeInsets.all(AppTheme.cardPadding),
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
    this.borderRadius = AppTheme.cardRadius,
    this.elevation = 1,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final isLime = color == AppColors.lime;
    final isSurface = color == AppColors.surface;

    Widget content = Padding(padding: padding, child: child);

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: content,
        ),
      );
    }

    final glass = LiquidGlassContainer(
      borderRadius: borderRadius,
      blurSigma: 2.0,
      tintColor: isSurface ? Colors.white : color,
      fillAlphaTop: isLime ? 0.78 : 0.68,
      fillAlphaBottom: isLime ? 0.56 : 0.46,
      useBackdropFilter: isLime,
      showShadow: elevation > 0,
      child: content,
    );

    if (margin != null) {
      return Padding(
        padding: margin!,
        child: RepaintBoundary(child: glass),
      );
    }

    return RepaintBoundary(child: glass);
  }
}
