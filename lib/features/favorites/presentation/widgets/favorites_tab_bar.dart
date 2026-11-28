import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';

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
    return Container(
      height: 48,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.nutriBorder),
      ),
      child: Row(
        children: [
          _TabSegment(
            label: 'Foods',
            isSelected: selectedTab == FavoriteType.food,
            onTap: () => onTabSelected(FavoriteType.food),
          ),
          const SizedBox(width: 4),
          _TabSegment(
            label: 'Recipes',
            isSelected: selectedTab == FavoriteType.recipe,
            onTap: () => onTabSelected(FavoriteType.recipe),
          ),
          const SizedBox(width: 4),
          _TabSegment(
            label: 'Meals',
            isSelected: selectedTab == FavoriteType.meal,
            onTap: () => onTabSelected(FavoriteType.meal),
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
      child: Material(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : context.nutriTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
