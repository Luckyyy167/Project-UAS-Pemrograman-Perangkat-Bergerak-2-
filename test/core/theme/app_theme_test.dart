import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_colors.dart';
import 'package:project_uas_kelompok_2/core/theme/app_text_styles.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';

void main() {
  test('AppColors mendefinisikan palet warna resmi Taskora dengan tepat', () {
    expect(AppColors.background, const Color(0xFFF7FAF6));
    expect(AppColors.lime, const Color(0xFFA8FF35));
    expect(AppColors.forest, const Color(0xFF0F1B15));
    expect(AppColors.surface, const Color(0xFFFFFFFF));
    expect(AppColors.overdue, const Color(0xFFE11D48));
    expect(AppColors.pending, const Color(0xFFF59E0B));
    expect(AppColors.completed, const Color(0xFF10B981));
    expect(AppColors.offlineBanner, const Color(0xFFD9F99D));
  });

  test('AppTextStyles mengikuti hierarki ukuran dan ketebalan Taskora', () {
    expect(AppTextStyles.statLarge.fontSize, inInclusiveRange(24, 32));
    expect(AppTextStyles.statLarge.fontWeight, FontWeight.w700);
    expect(AppTextStyles.pageTitle.fontSize, inInclusiveRange(20, 24));
    expect(AppTextStyles.cardTitle.fontSize, inInclusiveRange(16, 20));
    expect(AppTextStyles.cardTitle.fontWeight, FontWeight.w600);
    expect(AppTextStyles.body.fontSize, 14);
    expect(AppTextStyles.body.fontWeight, FontWeight.w400);
    expect(AppTextStyles.buttonLabel.fontSize, inInclusiveRange(12, 14));
    expect(AppTextStyles.statusLabel.fontSize, inInclusiveRange(12, 14));
  });

  testWidgets('AppTheme.light menerapkan tema global Taskora tanpa error', (
    WidgetTester tester,
  ) async {
    final theme = AppTheme.light;

    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.appBarTheme.backgroundColor, AppColors.forest);
    expect(theme.colorScheme.primary, AppColors.lime);
    expect(theme.colorScheme.onPrimary, AppColors.forest);
    expect(theme.cardTheme.color, AppColors.surface);
    expect(theme.navigationBarTheme.indicatorColor, AppColors.lime);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          appBar: AppBar(title: const Text('Taskora')),
          body: const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTheme.cardPadding),
              child: TextField(
                decoration: InputDecoration(hintText: 'Cari tugas...'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Taskora'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
