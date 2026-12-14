import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'animation_config.dart';

/// Pembungkus animasi getar horizontal (one-shot) untuk umpan balik validasi
/// tanpa mengubah struktur widget tree atau me-reset state FormField di dalamnya.
class TaskoraShakeWrapper extends StatefulWidget {
  final int triggerCount;
  final Widget child;
  final double amplitude;

  const TaskoraShakeWrapper({
    super.key,
    required this.triggerCount,
    required this.child,
    this.amplitude = 6.0,
  });

  @override
  State<TaskoraShakeWrapper> createState() => _TaskoraShakeWrapperState();
}

class _TaskoraShakeWrapperState extends State<TaskoraShakeWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: TaskoraAnimationConfig.fast,
    );
  }

  @override
  void didUpdateWidget(covariant TaskoraShakeWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount > oldWidget.triggerCount &&
        !TaskoraAnimationConfig.shouldReduceMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value;
        final decay = 1.0 - progress;
        final offsetX =
            math.sin(progress * math.pi * 4) * decay * widget.amplitude;
        return Transform.translate(
          offset: Offset(offsetX, 0),
          child: child,
        );
      },
    );
  }
}