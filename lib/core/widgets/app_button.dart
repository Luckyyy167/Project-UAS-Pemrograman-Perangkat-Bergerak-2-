import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Variasi visual tombol Taskora.
enum AppButtonVariant {
  primary,
  secondary,
  outlined,
  text,
}

/// Tombol reusable Taskora dengan dukungan ikon, status loading, dan variasi gaya.
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;

  /// Menampilkan indikator loading dan menonaktifkan interaksi.
  final bool isLoading;

  /// Mengisi lebar penuh parent bila true.
  final bool isFullWidth;

  /// Menandai aksi destruktif (menggunakan warna overdue).
  final bool isDestructive;

  final double height;
  final double borderRadius;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isDestructive = false,
    this.height = 48,
    this.borderRadius = AppTheme.buttonRadius,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;

  bool get _isInteractive => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = _isInteractive ? widget.onPressed : null;
    final foreground = _resolveForegroundColor();
    final background = _resolveBackgroundColor();
    final borderSide = _resolveBorderSide();

    final childContent = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: foreground),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.buttonLabel.copyWith(color: foreground),
          ),
        ),
        if (!widget.isLoading && widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, size: 18, color: foreground),
        ],
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      side: borderSide,
    );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(widget.isFullWidth ? double.infinity : 0, widget.height),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      backgroundColor: WidgetStatePropertyAll(background),
      foregroundColor: WidgetStatePropertyAll(foreground),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(shape),
    );

    final button = switch (widget.variant) {
      AppButtonVariant.primary || AppButtonVariant.secondary => ElevatedButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: childContent,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: childContent,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: childContent,
        ),
    };

    final showGlow = _hovered && _isInteractive;
    final isLime = widget.variant == AppButtonVariant.primary &&
        !widget.isDestructive;

    return MouseRegion(
      cursor: _isInteractive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutQuart,
        transformAlignment: Alignment.center,
        transform: Matrix4.translationValues(0, showGlow ? -2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: showGlow
              ? [
                  isLime
                      ? BoxShadow(
                          color:
                              const Color(0xFF84CC16).withValues(alpha: 0.38),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 6),
                        )
                      : BoxShadow(
                          color:
                              const Color(0xFF0F172A).withValues(alpha: 0.08),
                          blurRadius: 14,
                          spreadRadius: 0,
                          offset: const Offset(0, 5),
                        ),
                ]
              : const [],
        ),
        child: button,
      ),
    );
  }

  Color _resolveBackgroundColor() {
    if (!_isInteractive) {
      return switch (widget.variant) {
        AppButtonVariant.primary || AppButtonVariant.secondary =>
          AppColors.trackNeutral,
        AppButtonVariant.outlined || AppButtonVariant.text =>
          Colors.transparent,
      };
    }

    if (widget.isDestructive) {
      return switch (widget.variant) {
        AppButtonVariant.primary || AppButtonVariant.secondary =>
          AppColors.overdue,
        AppButtonVariant.outlined => AppColors.overdueSurface,
        AppButtonVariant.text => Colors.transparent,
      };
    }

    return switch (widget.variant) {
      AppButtonVariant.primary => AppColors.lime,
      AppButtonVariant.secondary => AppColors.forest,
      AppButtonVariant.outlined => AppColors.surface,
      AppButtonVariant.text => Colors.transparent,
    };
  }

  Color _resolveForegroundColor() {
    if (!_isInteractive) {
      return AppColors.textMuted;
    }

    if (widget.isDestructive) {
      return switch (widget.variant) {
        AppButtonVariant.primary || AppButtonVariant.secondary =>
          AppColors.surface,
        AppButtonVariant.outlined || AppButtonVariant.text =>
          AppColors.overdue,
      };
    }

    return switch (widget.variant) {
      AppButtonVariant.primary => AppColors.onLime,
      AppButtonVariant.secondary => AppColors.onForest,
      AppButtonVariant.outlined || AppButtonVariant.text => AppColors.forest,
    };
  }

  BorderSide _resolveBorderSide() {
    if (widget.variant != AppButtonVariant.outlined) {
      return BorderSide.none;
    }
    if (!_isInteractive) {
      return const BorderSide(color: AppColors.border);
    }
    return BorderSide(
      color: widget.isDestructive
          ? AppColors.overdue.withValues(alpha: 0.35)
          : AppColors.border,
    );
  }
}
