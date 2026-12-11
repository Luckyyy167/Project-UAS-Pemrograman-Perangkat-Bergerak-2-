import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/theme/app_colors.dart';
import 'package:project_uas_kelompok_2/core/theme/app_theme.dart';
import 'package:project_uas_kelompok_2/core/widgets/app_button.dart';
import 'package:project_uas_kelompok_2/core/widgets/app_card.dart';
import 'package:project_uas_kelompok_2/core/widgets/offline_banner.dart';
import 'package:project_uas_kelompok_2/core/widgets/status_badge.dart';
import 'package:project_uas_kelompok_2/core/widgets/taskora_bottom_navigation.dart';
import 'package:project_uas_kelompok_2/core/widgets/taskora_header.dart';
import 'package:project_uas_kelompok_2/core/widgets/taskora_logo.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';

Widget _wrapWithTheme(Widget child, {double width = 393}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('AppCard merender konten dan mendukung onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrapWithTheme(
        AppCard(
          onTap: () => tapped = true,
          child: const Text('Isi Kartu'),
        ),
      ),
    );

    expect(find.text('Isi Kartu'), findsOneWidget);
    await tester.tap(find.text('Isi Kartu'));
    expect(tapped, isTrue);
  });

  testWidgets('AppButton menangani variasi, disabled, dan loading tanpa memicu aksi', (
    tester,
  ) async {
    var primaryCount = 0;
    var disabledCount = 0;
    var loadingCount = 0;

    await tester.pumpWidget(
      _wrapWithTheme(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: 'Simpan',
              icon: Icons.save_outlined,
              onPressed: () => primaryCount++,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Sekunder',
              variant: AppButtonVariant.secondary,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Batal',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Teks',
              variant: AppButtonVariant.text,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Nonaktif',
              onPressed: null,
              icon: Icons.block,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Memproses',
              isLoading: true,
              onPressed: () => loadingCount++,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Hapus',
              isDestructive: true,
              variant: AppButtonVariant.outlined,
              onPressed: () => disabledCount++,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Simpan'));
    await tester.tap(find.text('Nonaktif'));
    await tester.tap(find.text('Memproses'));
    await tester.tap(find.text('Hapus'));

    expect(primaryCount, 1);
    expect(loadingCount, 0);
    expect(disabledCount, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('StatusBadge menampilkan label sesuai enum StatusTugas', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithTheme(
        const Wrap(
          spacing: 8,
          children: [
            StatusBadge(status: StatusTugas.terlewat),
            StatusBadge(status: StatusTugas.belumSelesai),
            StatusBadge(status: StatusTugas.selesai),
          ],
        ),
      ),
    );

    expect(find.text('Terlewati Tenggat'), findsOneWidget);
    expect(find.text('Belum Selesai'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('OfflineBanner tampil, compact, dan dapat disembunyikan', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithTheme(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OfflineBanner(),
            SizedBox(height: 8),
            OfflineBanner(compact: true, message: 'Offline'),
            OfflineBanner(visible: false, message: 'Tersembunyi'),
          ],
        ),
      ),
    );

    expect(find.text('Mode Offline'), findsOneWidget);
    expect(find.text('100% Aman'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Tersembunyi'), findsNothing);
  });

  testWidgets('TaskoraHeader, TaskoraLogo, dan TaskoraBottomNavigation berfungsi responsif', (
    tester,
  ) async {
    var bellTapped = false;
    var activeTab = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Column(
                children: [
                  TaskoraHeader(
                    title: 'Halo, Mahasiswa!',
                    subtitle: 'NIM: 362355401001',
                    leading: const TaskoraLogo(
                      size: TaskoraLogoSize.compact,
                      showWordmark: false,
                    ),
                    unreadNotificationCount: 2,
                    onNotificationTap: () => bellTapped = true,
                    bottom: const OfflineBanner(),
                  ),
                  const Expanded(
                    child: Center(
                      child: TaskoraLogo(size: TaskoraLogoSize.large),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: TaskoraBottomNavigation(
                selectedIndex: activeTab,
                onTap: (index) => setState(() => activeTab = index),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Halo, Mahasiswa!'), findsOneWidget);
    expect(find.text('Taskora'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Mata Kuliah'), findsOneWidget);
    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    expect(bellTapped, isTrue);

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(activeTab, 3);

    // Pastikan warna Lime dipakai pada tab aktif.
    final activeDecorations = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(
      activeDecorations.any((c) {
        final dec = c.decoration as BoxDecoration?;
        return dec?.color == AppColors.lime;
      }),
      isTrue,
    );
  });
}
