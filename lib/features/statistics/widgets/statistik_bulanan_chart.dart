import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/statistik_tugas.dart';

/// Circular Ring Gauge untuk menampilkan persentase penyelesaian tugas.
class RingkasanCircularGauge extends StatelessWidget {
  final double percentage;

  const RingkasanCircularGauge({
    super.key,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final safePercent = percentage.isNaN || percentage.isInfinite
        ? 0.0
        : percentage.clamp(0.0, 100.0);
    final targetProgress = safePercent / 100.0;
    final duration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.slow,
    );

    return SizedBox(
      width: 104,
      height: 104,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: targetProgress),
        duration: duration,
        curve: TaskoraAnimationConfig.easeOutExpo,
        builder: (context, animatedProgress, _) {
          final animatedLabel = '${(animatedProgress * 100).round()}%';
          return CustomPaint(
            painter: _RingGaugePainter(progress: animatedProgress),
            child: Center(
              child: Text(
                animatedLabel,
                style: AppTextStyles.progressPercent.copyWith(
                  color: AppColors.forest,
                  fontSize: 24,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingGaugePainter extends CustomPainter {
  final double progress;

  const _RingGaugePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColors.trackNeutral
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = AppColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final borderPaint = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawCircle(center, radius, borderPaint);

    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingGaugePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Grafik batang bulanan responsif yang membandingkan tugas selesai vs total tugas.
class StatistikBulananChart extends StatelessWidget {
  final List<StatistikBulananTugas> data;

  const StatistikBulananChart({
    super.key,
    required this.data,
  });

  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _labelBulan(int bulan) {
    if (bulan < 1 || bulan > 12) return '-';
    return _namaBulan[bulan - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            'Belum ada data bulanan.',
            style: AppTextStyles.bodySecondary,
          ),
        ),
      );
    }

    final maxTotal = data.fold<int>(
      0,
      (prev, item) => math.max(prev, item.total),
    );
    const maxBarHeight = 76.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 106,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(data.length, (index) {
              final item = data[index];
              final totalRatio = maxTotal == 0 ? 0.0 : item.total / maxTotal;
              final selesaiRatio =
                  maxTotal == 0 ? 0.0 : item.selesai / maxTotal;

              final totalHeight = item.total == 0
                  ? 6.0
                  : math.max(12.0, totalRatio * maxBarHeight);
              final selesaiHeight = item.selesai == 0
                  ? 4.0
                  : math.max(10.0, selesaiRatio * maxBarHeight);

              return Expanded(
                child: TaskoraAnimatedEntrance(
                  index: index,
                  slideBegin: const Offset(0, 0.08),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _BarPill(
                            height: selesaiHeight,
                            color: item.selesai == 0
                                ? AppColors.trackNeutral
                                : AppColors.forest,
                          ),
                          const SizedBox(width: 3),
                          _BarPill(
                            height: totalHeight,
                            color: item.total == 0
                                ? AppColors.trackNeutral
                                : AppColors.lime,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _labelBulan(item.bulan),
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: const [
            _LegendDot(color: AppColors.forest, label: 'Selesai'),
            _LegendDot(color: AppColors.lime, label: 'Total'),
          ],
        ),
      ],
    );
  }
}

class _BarPill extends StatelessWidget {
  final double height;
  final Color color;

  const _BarPill({
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final duration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.slow,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: height),
      duration: duration,
      curve: TaskoraAnimationConfig.easeOutExpo,
      builder: (context, animatedHeight, _) {
        return Container(
          width: 8,
          height: animatedHeight,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppTheme.pillRadius),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}