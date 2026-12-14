import 'package:flutter/material.dart';
import 'animation_config.dart';

class TaskoraPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  TaskoraPageRoute({
    required this.builder,
    super.settings,
  }) : super(
          transitionDuration: TaskoraAnimationConfig.normal,
          reverseTransitionDuration: TaskoraAnimationConfig.fast,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (TaskoraAnimationConfig.shouldReduceMotion(context)) {
              return child;
            }

            final curved = CurvedAnimation(
              parent: animation,
              curve: TaskoraAnimationConfig.easeOutExpo,
              reverseCurve: Curves.easeInCubic,
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0.0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}