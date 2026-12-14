import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/animations/animated_counter.dart';
import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../repositories/tugas_repository.dart';

/// Bagian ringkasan statistik tugas pada Dashboard Beranda.
class DashboardSummarySection extends StatelessWidget {
  final TugasRingkasan ringkasan;

  const DashboardSummarySection({
    super.key,
    required this.ringkasan,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = ringkasan.total == 0
        ? 'Belum Ada Tugas'
        : ringkasan.terlambat > 0
            ? 'Perlu Perhatian'
            : ringkasan.selesai == ringkasan.total
                ? 'Semua Tuntas'
                : 'Progres Baik';

    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskoraAnimatedEntrance(
          index: 0,
          child: AppCard(
            color: AppColors.lime,
            borderColor: AppColors.lime,
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Tugas Kuliah',
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.onLime,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 20,
                        runSpacing: 8,
                        children: [
                          _HeroMetricItem(
                            label: 'Total Tugas',
                            value: '${ringkasan.total}',
                          ),
                          _HeroMetricItem(
                            label: 'Belum Selesai',
                            value: '${ringkasan.belumSelesai}',
                          ),
                        ],
                      ),
                      AnimatedSize(
                        duration: switchDuration,
                        curve: TaskoraAnimationConfig.easeOutExpo,
                        alignment: Alignment.centerLeft,
                        child: ringkasan.terlambat > 0
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.overdue,
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.pillRadius,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        size: 14,
                                        color: AppColors.surface,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '${ringkasan.terlambat} Terlewati Tenggat',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppTextStyles.statusLabel.copyWith(
                                            color: AppColors.surface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CompletionRingGauge(
                      percentage: ringkasan.persentaseSelesai,
                      label: '${ringkasan.persenSelesaiBulat}%',
                    ),
                    const SizedBox(height: 6),
                    AnimatedSwitcher(
                      duration: switchDuration,
                      child: Text(
                        statusLabel,
                        key: ValueKey(statusLabel),
                        style: AppTextStyles.statusLabel.copyWith(
                          color: AppColors.onLime,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 320;
            final cards = [
              _MiniMetricCard(
                label: 'Selesai',
                value: '${ringkasan.selesai}',
                accentColor: AppColors.completed,
                textColor: AppColors.completedText,
                icon: Icons.check_circle_outline_rounded,
              ),
              _MiniMetricCard(
                label: 'Tertunda',
                value: '${ringkasan.belumTerlambat}',
                accentColor: AppColors.pending,
                textColor: AppColors.pendingText,
                icon: Icons.schedule_rounded,
              ),
              _MiniMetricCard(
                label: 'Terlewati',
                value: '${ringkasan.terlambat}',
                accentColor: AppColors.overdue,
                textColor: AppColors.overdue,
                icon: Icons.warning_amber_rounded,
              ),
            ];

            if (isNarrow) {
              return Column(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    TaskoraAnimatedEntrance(
                      index: i + 1,
                      child: cards[i],
                    ),
                    if (i < cards.length - 1) const SizedBox(height: 8),
                  ],
                ],
              );
            }

            return Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(
                    child: TaskoraAnimatedEntrance(
                      index: i + 1,
                      child: cards[i],
                    ),
                  ),
                  if (i < cards.length - 1) const SizedBox(width: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroMetricItem extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetricItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final numericValue = int.tryParse(value) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onLime.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 2),
        TaskoraAnimatedCounter(
          value: numericValue,
          style: AppTextStyles.statLarge.copyWith(
            color: AppColors.onLime,
            fontSize: 30,
          ),
        ),
      ],
    );
  }
}

class _MiniMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  final Color textColor;
  final IconData icon;

  const _MiniMetricCard({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.textColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final numericValue = int.tryParse(value) ?? 0;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TaskoraAnimatedCounter(
            value: numericValue,
            style: AppTextStyles.progressPercent.copyWith(
              fontSize: 22,
              color: AppColors.forest,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionRingGauge extends StatelessWidget {
  final double percentage;
  final String label;

  const _CompletionRingGauge({
    required this.percentage,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (percentage / 100).clamp(0.0, 1.0);
    final duration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.slow,
    );

    return SizedBox(
      width: 84,
      height: 84,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: duration,
        curve: TaskoraAnimationConfig.easeOutExpo,
        builder: (context, animatedProgress, _) {
          return CustomPaint(
            painter: _RingGaugePainter(progress: animatedProgress),
            child: Center(
              child: Text(
                '${(animatedProgress * 100).round()}%',
                style: AppTextStyles.progressPercent.copyWith(
                  fontSize: 20,
                  color: AppColors.onLime,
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
    const strokeWidth = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = AppColors.forest
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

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