import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Ukuran tampilan [TaskoraLogo].
enum TaskoraLogoSize {
  compact,
  medium,
  large,
}

/// Widget identitas visual Taskora dengan rasio ikon 1:1 yang proporsional.
class TaskoraLogo extends StatelessWidget {
  final TaskoraLogoSize size;

  /// Menampilkan nama aplikasi "Taskora" di bawah/samping ikon.
  final bool showWordmark;

  /// Menyusun ikon dan teks secara horizontal jika true, vertikal jika false.
  final bool horizontal;

  /// Warna teks wordmark. Default mengikuti [AppColors.forest].
  final Color? wordmarkColor;

  const TaskoraLogo({
    super.key,
    this.size = TaskoraLogoSize.medium,
    this.showWordmark = true,
    this.horizontal = false,
    this.wordmarkColor,
  });

  @override
  Widget build(BuildContext context) {
    final iconDimension = switch (size) {
      TaskoraLogoSize.compact => 28.0,
      TaskoraLogoSize.medium => 40.0,
      TaskoraLogoSize.large => 56.0,
    };

    final fontSize = switch (size) {
      TaskoraLogoSize.compact => 15.0,
      TaskoraLogoSize.medium => 18.0,
      TaskoraLogoSize.large => 20.0,
    };

    final mark = SizedBox.square(
      dimension: iconDimension,
      child: CustomPaint(
        painter: _TaskoraMarkPainter(),
      ),
    );

    if (!showWordmark) {
      return mark;
    }

    final textWidget = Text(
      'Taskora',
      style: AppTextStyles.sectionHeading.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: wordmarkColor ?? AppColors.forest,
        letterSpacing: -0.3,
      ),
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: 8),
          textWidget,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: 8),
        textWidget,
      ],
    );
  }
}

class _TaskoraMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final limePaint = Paint()..color = AppColors.lime;
    final forestPaint = Paint()..color = AppColors.forest;
    final midPaint = Paint()..color = AppColors.completed;

    // Bilah atas miring (Lime) membentuk atap huruf T.
    final topBar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.14, w * 0.72, h * 0.22),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(topBar, limePaint);

    // Bilah tengah (accent transisi).
    final midBar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.41, w * 0.44, h * 0.20),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(midBar, midPaint);

    // Batang bawah (Forest) membentuk dasar huruf T.
    final stem = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.65, w * 0.24, h * 0.23),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(stem, forestPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
