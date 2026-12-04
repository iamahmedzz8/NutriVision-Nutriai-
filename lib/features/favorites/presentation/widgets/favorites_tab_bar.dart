
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class FavoritesTabBar extends StatelessWidget {
  final FavoriteType selectedTab;
  final ValueChanged<FavoriteType> onTabSelected;

  const FavoritesTabBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      constraints: const BoxConstraints(
        minHeight: 48,
      ),

      padding: const EdgeInsets.all(5),

      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.nutriBorder,
        ),
      ),

      child: Row(
        children: [
          // Foods
          _TabSegment(
            label: l10n.favoriteFoods,
            isSelected:
            selectedTab == FavoriteType.food,
            onTap: () =>
                onTabSelected(FavoriteType.food),
          ),

          const SizedBox(width: 4),

          // Recipes
          _TabSegment(
            label: l10n.favoriteRecipes,
            isSelected:
            selectedTab == FavoriteType.recipe,
            onTap: () =>
                onTabSelected(FavoriteType.recipe),
          ),

          const SizedBox(width: 4),

          // Meals
          _TabSegment(
            label: l10n.favoriteMeals,
            isSelected:
            selectedTab == FavoriteType.meal,
            onTap: () =>
                onTabSelected(FavoriteType.meal),
          ),
        ],
      ),
    );
  }
}

class _TabSegment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,

        child: Material(
          color: isSelected
              ? AppColors.primary
              : Colors.transparent,

          borderRadius: BorderRadius.circular(12),

          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),

            child: Container(
              constraints: const BoxConstraints(
                minHeight: 38,
              ),

              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 8,
              ),

              alignment: Alignment.center,

              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : context.nutriTextSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
