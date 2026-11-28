import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/food_emoji_badge.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class MealFoodItemTile extends StatelessWidget {
  final MealFoodItemEntity item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const MealFoodItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          FoodEmojiBadge(
            emoji: item.food.emoji,
            size: 48,
            borderRadius: 14,
            emojiSize: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.nutriTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.servingGrams.round()}g · ${item.calories} kcal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.nutriTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove food',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: context.nutriTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
