import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

enum NutriNavTab { home, meals, ai, progress, profile }

class NutriBottomNavBar extends StatelessWidget {
  final NutriNavTab activeTab;
  final ValueChanged<NutriNavTab> onTabSelected;

  const NutriBottomNavBar({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 61,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(28),
        border: context.isDarkMode
            ? Border.all(color: context.nutriBorder)
            : null,
        boxShadow: context.nutriCardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                isSelected: activeTab == NutriNavTab.home,
                onTap: () => onTabSelected(NutriNavTab.home),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.menu_rounded,
                label: 'Meals',
                isSelected: activeTab == NutriNavTab.meals,
                onTap: () => onTabSelected(NutriNavTab.meals),
              ),
            ),
          ),
          Material(
            color: AppColors.aiPurple,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => onTabSelected(NutriNavTab.ai),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '✦',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'NutriAI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.pie_chart_outline_rounded,
                label: 'Progress',
                isSelected: activeTab == NutriNavTab.progress,
                onTap: () => onTabSelected(NutriNavTab.progress),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.person_outline_rounded,
                selectedEmoji: '😊',
                label: 'Profile',
                isSelected: activeTab == NutriNavTab.profile,
                onTap: () => onTabSelected(NutriNavTab.profile),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String? selectedEmoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    this.selectedEmoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : context.nutriTextSecondary;
    final duration = MediaQuery.maybeOf(context)?.disableAnimations ?? false
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.12 : 1,
              duration: duration,
              curve: Curves.easeOutBack,
              child: isSelected && selectedEmoji != null
                  ? Text(
                      selectedEmoji!,
                      style: const TextStyle(fontSize: 18, height: 1),
                    )
                  : Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
