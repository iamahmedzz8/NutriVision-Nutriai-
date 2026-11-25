import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/food_emoji_badge.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

class FoodResultCard extends StatelessWidget {
  final FoodItemEntity food;
  final FoodSortBy activeSort;
  final VoidCallback onTap;

  const FoodResultCard({
    super.key,
    required this.food,
    required this.activeSort,
    required this.onTap,
  });

  String _macroSubtitle() {
    switch (activeSort) {
      case FoodSortBy.calories:
      case FoodSortBy.protein:
        return '${food.defaultProtein}g protein';
      case FoodSortBy.carbs:
        return '${food.defaultCarbs}g carbs';
      case FoodSortBy.fat:
        return '${food.defaultFat}g fat';
    }
  }

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          FoodEmojiBadge(emoji: food.emoji),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  food.servingLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.nutriTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.nutriTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${food.defaultCalories} kcal',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.nutriTextPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _macroSubtitle(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
