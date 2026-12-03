
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/services/food_image_service.dart';
import 'package:nutrivision/core/widgets/food_image_widget.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/features/food_analysis/presentation/localization/food_localization.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    final food = item.food;

    final displayName = FoodLocalization.name(
      l10n,
      food,
    );

    final servingUnit = item.isLiquid
        ? l10n.milliliterUnit
        : l10n.gramUnit;

    final displaySubtitle =
        '${numberFormat.format(item.servingAmount.round())} '
        '$servingUnit'
        ' · '
        '${numberFormat.format(item.calories)} '
        '${l10n.kcalUnit}';

    return NutriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          // Food image with local and emoji fallbacks.
          FoodImageWidget(
            imageUrl: food.imageUrl,
            assetPath: FoodImageService.assetFor(
              food.name,
            ),
            emoji: FoodImageService.emojiFor(
              food.name,
              fallback: food.emoji,
            ),
            width: 48,
            height: 48,
            borderRadius: 14,
            emojiSize: 24,
            backgroundColor: context.nutriIconTint,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.nutriTextPrimary,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  displaySubtitle,
                  textAlign: TextAlign.start,
                  maxLines: 2,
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
            tooltip: l10n.removeFood,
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
