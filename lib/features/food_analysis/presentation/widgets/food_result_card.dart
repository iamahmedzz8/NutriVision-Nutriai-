
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/services/food_image_service.dart';
import 'package:nutrivision/core/widgets/food_image_widget.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/presentation/localization/food_localization.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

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

  String _macroSubtitle(
      AppLocalizations l10n,
      NumberFormat numberFormat,
      ) {
    switch (activeSort) {
      case FoodSortBy.calories:
      case FoodSortBy.protein:
        return '${numberFormat.format(food.defaultProtein)} '
            '${l10n.gramUnit} ${l10n.protein}';

      case FoodSortBy.carbs:
        return '${numberFormat.format(food.defaultCarbs)} '
            '${l10n.gramUnit} ${l10n.carbs}';

      case FoodSortBy.fat:
        return '${numberFormat.format(food.defaultFat)} '
            '${l10n.gramUnit} ${l10n.fat}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    final displayName = FoodLocalization.name(
      l10n,
      food,
    );

    final displayServing = FoodLocalization.servingLabel(
      l10n,
      food,
      numberFormat,
    );

    return NutriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          FoodImageWidget(
            imageUrl: food.imageUrl,
            assetPath: FoodImageService.assetFor(food.name),
            emoji: FoodImageService.emojiFor(
              food.name,
              fallback: food.emoji,
            ),
            width: 54,
            height: 54,
            borderRadius: 14,
            emojiSize: 30,
            backgroundColor: context.nutriIconTint,
          ),

          const SizedBox(width: 12),

          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayServing,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.nutriTextSecondary,
                  ),
                ),

                const SizedBox(height: 2),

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

                if (food.source == FoodSource.usda) ...[
                  const SizedBox(height: 3),

                  Text(
                    'USDA',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: context.nutriTextSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${numberFormat.format(food.defaultCalories)} '
                      '${l10n.kcalUnit}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.nutriTextPrimary,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  _macroSubtitle(l10n, numberFormat),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
