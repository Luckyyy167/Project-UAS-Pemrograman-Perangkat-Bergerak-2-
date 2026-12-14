import 'package:flutter/material.dart';
import 'animation_config.dart';

class TaskoraAnimatedPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final Duration duration;
  final bool enabled;

  const TaskoraAnimatedPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = TaskoraAnimationConfig.defaultPressScale,
    this.duration = TaskoraAnimationConfig.instant,
    this.enabled = true,
  });

  @override
  State<TaskoraAnimatedPressScale> createState() =>
      _TaskoraAnimatedPressScaleState();
}

class _TaskoraAnimatedPressScaleState extends State<TaskoraAnimatedPressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!mounted || !widget.enabled) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);
    final effectiveDuration =
        reduceMotion ? Duration.zero : widget.duration;
    final targetScale =
        (_isPressed && widget.enabled && !reduceMotion)
            ? widget.pressedScale
            : 1.0;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        onLongPress: widget.enabled ? widget.onLongPress : null,
        child: AnimatedScale(
          scale: targetScale,
          duration: effectiveDuration,
          curve: TaskoraAnimationConfig.easeOutExpo,
          child: widget.child,
        ),
      ),
    );
  }
}