import 'package:flutter/material.dart';

/// Palet warna resmi Taskora.
class AppColors {
  AppColors._();

  // Warna utama Taskora.
  static const Color background = Color(0xFFF7FAF6);
  static const Color lime = Color(0xFFA8FF35);
  static const Color forest = Color(0xFF0F1B15);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color overdue = Color(0xFFE11D48);
  static const Color pending = Color(0xFFF59E0B);
  static const Color completed = Color(0xFF10B981);
  static const Color offlineBanner = Color(0xFFD9F99D);

  // Warna teks dan batas kontras tinggi.
  static const Color textPrimary = forest;
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color onLime = forest;
  static const Color onForest = surface;
  static const Color onOfflineBanner = forest;

  // Warna permukaan pendukung & border.
  static const Color inputFill = Color(0xFFF3F6F2);
  static const Color border = Color(0xFFE2E8E4);
  static const Color divider = Color(0xFFEDF1ED);
  static const Color trackNeutral = Color(0xFFE8ECE8);

  // Latar lembut & warna teks untuk status badge (kontras terjaga).
  static const Color overdueSurface = Color(0xFFFFE4E6);
  static const Color pendingSurface = Color(0xFFFEF3C7);
  static const Color pendingText = Color(0xFF92400E);
  static const Color completedSurface = Color(0xFFD1FAE5);
  static const Color completedText = Color(0xFF065F46);

  // Bayangan lembut standar kartu Taskora: 0 4px 12px rgba(15, 27, 21, 0.06).
  static const Color shadowColor = Color.fromRGBO(15, 27, 21, 0.06);

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: shadowColor,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}
