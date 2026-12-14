import 'package:flutter/material.dart';

import '../animations/animation_config.dart';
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

  bool get _isInteractive => onPressed != null && !isLoading;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted || !widget._isInteractive) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  void didUpdateWidget(covariant AppButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget._isInteractive && _isPressed) {
      _isPressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = widget._isInteractive ? widget.onPressed : null;
    final foreground = _resolveForegroundColor();
    final background = _resolveBackgroundColor();
    final borderSide = _resolveBorderSide();
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);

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

    final targetScale = (_isPressed && widget._isInteractive && !reduceMotion)
        ? TaskoraAnimationConfig.defaultPressScale
        : 1.0;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: TaskoraAnimationConfig.effectiveDuration(
          context,
          TaskoraAnimationConfig.instant,
        ),
        curve: TaskoraAnimationConfig.easeOutExpo,
        child: button,
      ),
    );
  }

  Color _resolveBackgroundColor() {
    if (!widget._isInteractive) {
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
    if (!widget._isInteractive) {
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
    if (!widget._isInteractive) {
      return const BorderSide(color: AppColors.border);
    }
    return BorderSide(
      color: widget.isDestructive
          ? AppColors.overdue.withValues(alpha: 0.35)
          : AppColors.border,
    );
  }
}