import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'animation_config.dart';

class TaskoraAnimatedEntrance extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration? delay;
  final Duration? duration;
  final Offset slideBegin;
  final double? scaleBegin;
  final Curve curve;
  final bool enabled;

  const TaskoraAnimatedEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delay,
    this.duration,
    this.slideBegin = const Offset(0, 0.04),
    this.scaleBegin,
    this.curve = TaskoraAnimationConfig.easeOutExpo,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled || TaskoraAnimationConfig.shouldReduceMotion(context)) {
      return child;
    }

    final effectiveDelay =
        delay ?? TaskoraAnimationConfig.staggerDelayFor(index);
    final effectiveDuration = duration ?? TaskoraAnimationConfig.normal;

    var effect = child
        .animate(delay: effectiveDelay)
        .fadeIn(duration: effectiveDuration, curve: curve)
        .slide(
          begin: slideBegin,
          end: Offset.zero,
          duration: effectiveDuration,
          curve: curve,
        );

    if (scaleBegin != null) {
      effect = effect.scale(
        begin: Offset(scaleBegin!, scaleBegin!),
        end: const Offset(1.0, 1.0),
        duration: effectiveDuration,
        curve: curve,
      );
    }

    return effect;
  }
}