import 'package:flutter/material.dart';

import '../../views/widgets/liquid_glass_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Item tab pada [TaskoraBottomNavigation].
class TaskoraNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const TaskoraNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Navigasi bawah reusable dengan lima tab resmi Taskora.
class TaskoraBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  /// Daftar item navigasi. Default 5 tab Taskora:
  /// Beranda, Tugas, Mata Kuliah, Statistik, dan Profil.
  final List<TaskoraNavItem> items;

  static const List<TaskoraNavItem> defaultItems = [
    TaskoraNavItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    TaskoraNavItem(
      label: 'Tugas',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
    ),
    TaskoraNavItem(
      label: 'Mata Kuliah',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    TaskoraNavItem(
      label: 'Statistik',
      icon: Icons.bar_chart_rounded,
      activeIcon: Icons.bar_chart_rounded,
    ),
    TaskoraNavItem(
      label: 'Profil',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  const TaskoraBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.items = defaultItems,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: LiquidGlassContainer(
          borderRadius: 32,
          blurSigma: 4.0,
          fillAlphaTop: 0.72,
          fillAlphaBottom: 0.54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Stack(
              children: [
                if (items.isNotEmpty)
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.fastOutSlowIn,
                      alignment: Alignment(
                        items.length <= 1
                            ? 0.0
                            : -1.0 + (2.0 * selectedIndex / (items.length - 1)),
                        -0.65,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 1 / items.length,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 49,
                            height: 31,
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(
                                AppTheme.pillRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = index == selectedIndex;

                    return Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onTap(index),
                          borderRadius: BorderRadius.circular(14),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 5,
                                  ),
                                  child: Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    size: 21,
                                    color: isSelected
                                        ? AppColors.onLime
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    style: AppTextStyles.statusLabel.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.forest
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
