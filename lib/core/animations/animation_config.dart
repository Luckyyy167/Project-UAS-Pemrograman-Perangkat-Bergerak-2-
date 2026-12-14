import 'package:flutter/material.dart';


class TaskoraAnimationConfig {
  TaskoraAnimationConfig._();

  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration chart = Duration(milliseconds: 450);

  static const Duration staggerStep = Duration(milliseconds: 40);
  static const Duration maxStaggerDelay = Duration(milliseconds: 200);

  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeInOutCubic = Curves.easeInOutCubic;
  static const Curve springCurve = Curves.easeOutBack;

  static const double defaultSlideOffsetY = 14.0;
  static const double defaultSlideOffsetX = 16.0;
  static const double defaultPressScale = 0.97;

  static Duration staggerDelayFor(int index, {Duration? step}) {
    final base = step ?? staggerStep;
    final calculatedMs = base.inMilliseconds * index;
    final clampedMs = calculatedMs.clamp(0, maxStaggerDelay.inMilliseconds);
    return Duration(milliseconds: clampedMs);
  }

  static bool shouldReduceMotion(BuildContext context) {
    final mediaQuery = MediaQuery.maybeOf(context);
    if (mediaQuery == null) return false;
    return mediaQuery.disableAnimations || mediaQuery.accessibleNavigation;
  }

  static Duration effectiveDuration(BuildContext context, Duration duration) {
    return shouldReduceMotion(context) ? Duration.zero : duration;
  }
}