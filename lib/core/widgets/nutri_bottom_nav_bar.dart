import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    final arabic =
        Localizations.localeOf(context).languageCode == 'ar';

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
          // Home
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.home_outlined,
                label: l10n.home,
                isSelected:
                activeTab == NutriNavTab.home,
                onTap: () =>
                    onTabSelected(NutriNavTab.home),
              ),
            ),
          ),

          // Meals
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.menu_rounded,
                label: arabic ? 'الوجبات' : 'Meals',
                isSelected:
                activeTab == NutriNavTab.meals,
                onTap: () =>
                    onTabSelected(NutriNavTab.meals),
              ),
            ),
          ),

          // NutriAI
          Material(
            color: AppColors.aiPurple,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () =>
                  onTabSelected(NutriNavTab.ai),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    const Text(
                      '✦',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      l10n.nutriAI,
                      style: const TextStyle(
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

          // Progress
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.pie_chart_outline_rounded,
                label: l10n.progress,
                isSelected:
                activeTab == NutriNavTab.progress,
                onTap: () =>
                    onTabSelected(NutriNavTab.progress),
              ),
            ),
          ),

          // Profile
          Expanded(
            child: Center(
              child: _NavItem(
                icon: Icons.person_outline_rounded,
                selectedEmoji: '😊',
                label: l10n.profile,
                isSelected:
                activeTab == NutriNavTab.profile,
                onTap: () =>
                    onTabSelected(NutriNavTab.profile),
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
    final color = isSelected
        ? AppColors.primary
        : context.nutriTextSecondary;

    final duration =
    MediaQuery.maybeOf(context)?.disableAnimations ??
        false
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.12 : 1,
                duration: duration,
                curve: Curves.easeOutBack,
                child: isSelected &&
                    selectedEmoji != null
                    ? Text(
                  selectedEmoji!,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1,
                  ),
                )
                    : Icon(
                  icon,
                  size: 18,
                  color: color,
                ),
              ),

              const SizedBox(height: 2),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
