import 'package:flutter/material.dart';

import '../../views/widgets/liquid_glass_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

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
class TaskoraBottomNavigation extends StatefulWidget {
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
  State<TaskoraBottomNavigation> createState() =>
      _TaskoraBottomNavigationState();
}

class _TaskoraBottomNavigationState extends State<TaskoraBottomNavigation> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final selectedIndex = widget.selectedIndex;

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
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 32,
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(
                        items.length <= 1
                            ? 0.0
                            : -1.0 + (2.0 * selectedIndex / (items.length - 1)),
                        0.0,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 1 / items.length,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 56,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(16),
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
                    final isHovered = _hoveredIndex == index && !isSelected;

                    return Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoveredIndex = index),
                        onExit: (_) {
                          if (_hoveredIndex == index) {
                            setState(() => _hoveredIndex = null);
                          }
                        },
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => widget.onTap(index),
                            borderRadius: BorderRadius.circular(14),
                            splashFactory: NoSplash.splashFactory,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 50),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 80),
                                curve: Curves.easeOutQuart,
                                transformAlignment: Alignment.center,
                                transform: Matrix4.translationValues(
                                  0,
                                  isHovered ? -2 : 0,
                                  0,
                                ),
                                decoration: BoxDecoration(
                                  color: isHovered
                                      ? Colors.white.withValues(alpha: 0.20)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: isHovered
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF0F172A)
                                                .withValues(alpha: 0.08),
                                            blurRadius: 14,
                                            offset: const Offset(0, 5),
                                          ),
                                        ]
                                      : const [],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 32,
                                      child: Center(
                                        child: Icon(
                                          isSelected
                                              ? item.activeIcon
                                              : item.icon,
                                          size: 22,
                                          color: isSelected
                                              ? AppColors.onLime
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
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
