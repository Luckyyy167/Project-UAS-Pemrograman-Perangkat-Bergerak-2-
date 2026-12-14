import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

class TaskoraSmoothScrollBehavior extends MaterialScrollBehavior {
  const TaskoraSmoothScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    };
}