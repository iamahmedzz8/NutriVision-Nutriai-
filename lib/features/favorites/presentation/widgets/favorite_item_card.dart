
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/services/food_image_service.dart';
import 'package:nutrivision/core/widgets/food_image_widget.dart';
import 'package:nutrivision/core/widgets/food_emoji_badge.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/food_analysis/presentation/localization/food_localization.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:nutrivision/features/meal_tracking/presentation/localization/meal_localization.dart';
import 'package:nutrivision/features/recommendations/presentation/localization/recipe_localization.dart';

class FavoriteItemCard extends StatelessWidget {
  final FavoriteItemEntity item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const FavoriteItemCard({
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

    final isCommercialProduct =
    item.id.startsWith('off_');

    final displayTitle = switch (item.type) {
      FavoriteType.food => FoodLocalization.nameById(
        l10n,
        item.id,
        item.title,
      ),

      FavoriteType.recipe => RecipeLocalization.title(
        l10n,
        item.id,
        item.title,
      ),

      FavoriteType.meal => MealLocalization.nameById(
        l10n,
        item.id,
        item.title,
      ),
    };

    final displaySubtitle =
        '${numberFormat.format(item.calories)} '
        '${l10n.kcalUnit}'
        ' · '
        '${numberFormat.format(item.proteinGrams)} '
        '${l10n.gramUnit} ${l10n.protein}';

    return NutriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          // Food image or recipe / meal icon.
          if (item.type == FavoriteType.food)
            FoodImageWidget(
              imageUrl: item.imageUrl,

              assetPath: isCommercialProduct
                  ? null
                  : FoodImageService.assetFor(
                item.title,
              ),

              emoji: FoodImageService.emojiFor(
                item.title,
                fallback: item.emoji,
              ),

              width: 54,
              height: 54,
              borderRadius: 14,
              emojiSize: 30,

              fit: isCommercialProduct
                  ? BoxFit.contain
                  : BoxFit.cover,

              backgroundColor: context.nutriIconTint,
            )
          else
            FoodEmojiBadge(
              emoji: item.emoji,
            ),

          const SizedBox(width: 12),

          // Favorite information.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayTitle,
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

          const SizedBox(width: 4),

          // Remove favorite action.
          IconButton(
            onPressed: onRemove,
            tooltip: l10n.removeFromFavorites,
            icon: const Icon(
              Icons.favorite_rounded,
              size: 22,
              color: AppColors.figmaError,
            ),
          ),
        ],
      ),
    );
  }
}
