import 'package:flutter/material.dart';

import '../../views/widgets/liquid_glass_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Kartu reusable standar Taskora dengan sudut 16 px, padding 16 px,
/// latar putih, dan bayangan lembut.
class AppCard extends StatefulWidget {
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
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final isLime = widget.color == AppColors.lime;
    final isSurface = widget.color == AppColors.surface;
    final interactive = widget.onTap != null;

    Widget content = Padding(padding: widget.padding, child: widget.child);

    if (interactive) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: radius,
          child: content,
        ),
      );
    }

    Widget glass = LiquidGlassContainer(
      borderRadius: widget.borderRadius,
      blurSigma: 4.0,
      tintColor: isSurface ? Colors.white : widget.color,
      fillAlphaTop: isLime ? 0.78 : 0.68,
      fillAlphaBottom: isLime ? 0.56 : 0.46,
      useBackdropFilter: isLime && !interactive,
      showShadow: widget.elevation > 0,
      enableShimmer: isLime,
      isHighlighted: _pressed || _hovered,
      child: content,
    );

    if (interactive) {
      final scale = _pressed
          ? 0.97
          : _hovered
              ? 1.015
              : 1.0;
      final dy = _hovered && !_pressed ? -2.0 : 0.0;
      final duration = Duration(milliseconds: _pressed ? 50 : 80);

      glass = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutQuart,
          transformAlignment: Alignment.center,
          transform: Matrix4.identity()
            ..translateByDouble(0.0, dy, 0.0, 1.0)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          child: glass,
        ),
      );
    }

    if (widget.margin != null) {
      return Padding(
        padding: widget.margin!,
        child: RepaintBoundary(child: glass),
      );
    }

    return RepaintBoundary(child: glass);
  }
}
