import 'package:flutter/material.dart';
import 'animation_config.dart';

class TaskoraAnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;
  final Curve curve;

  const TaskoraAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = TaskoraAnimationConfig.slow,
    this.curve = TaskoraAnimationConfig.easeOutExpo,
  });

  @override
  Widget build(BuildContext context) {
    if (TaskoraAnimationConfig.shouldReduceMotion(context)) {
      return Text('$prefix$value$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, _) {
        return Text(
          '$prefix${animatedValue.round()}$suffix',
          style: style,
        );
      },
    );
  }
}