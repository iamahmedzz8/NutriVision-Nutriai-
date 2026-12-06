
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class FoodLocalization {
  FoodLocalization._();

  // Translate category labels without changing filter values.

  static String category(
      AppLocalizations l10n,
      String category,
      ) {
    return switch (category.trim().toLowerCase()) {
      'chicken' => l10n.categoryChicken,
      'rice' => l10n.categoryRice,
      'eggs' => l10n.categoryEggs,
      'tuna' => l10n.categoryTuna,
      'potatoes' => l10n.categoryPotatoes,
      'oats' => l10n.categoryOats,
      'fruits' => l10n.categoryFruits,
      'vegetables' => l10n.categoryVegetables,
      _ => category,
    };
  }

  // Translate known mock food IDs only.
  // External API food names remain unchanged.

  static String nameById(
      AppLocalizations l10n,
      String id,
      String originalName,
      ) {
    return switch (id) {
      'food_chicken_breast' => l10n.chickenBreast,
      'food_boiled_egg' => l10n.boiledEgg,
      'food_tuna_water' => l10n.tunaInWater,
      'food_white_rice' => l10n.whiteRice,
      'food_brown_rice' => l10n.brownRice,
      'food_protein_oatmeal' => l10n.proteinOatmeal,
      'food_salad' => l10n.salad,
      'food_sweet_potato' => l10n.bakedSweetPotato,
      'food_banana' => l10n.banana,
      'food_broccoli' => l10n.steamedBroccoli,
      _ => originalName,
    };
  }

  static String name(
      AppLocalizations l10n,
      FoodItemEntity food,
      ) {
    if (food.source != FoodSource.mock) {
      return food.name;
    }

    return nameById(
      l10n,
      food.id,
      food.name,
    );
  }

  // Translate preparation labels for mock foods.

  static String preparation(
      AppLocalizations l10n,
      FoodItemEntity food,
      ) {
    if (food.source != FoodSource.mock) {
      return food.preparation;
    }

    return switch (
    food.preparation.trim().toLowerCase()
    ) {
      'grilled' => l10n.preparationGrilled,
      'hard boiled' => l10n.preparationHardBoiled,
      'drained' => l10n.preparationDrained,
      'steamed' => l10n.preparationSteamed,
      'cooked' => l10n.preparationCooked,
      'cooked with milk' =>
      l10n.preparationCookedWithMilk,
      'fresh mixed greens' =>
      l10n.preparationMixedGreens,
      'roasted' => l10n.preparationRoasted,
      'fresh' => l10n.preparationFresh,
      _ => food.preparation,
    };
  }

  // Translate serving labels using the correct unit.
  // Solid foods use grams, liquids use milliliters.

  static String servingLabel(
      AppLocalizations l10n,
      FoodItemEntity food,
      NumberFormat numberFormat,
      ) {
    final amount = numberFormat.format(
      food.defaultServingAmount,
    );

    // Handle liquid products before source-specific labels.

    if (food.isLiquid) {
      return '$amount ${l10n.milliliterUnit}';
    }

    // Preserve existing external food serving labels.

    if (food.source != FoodSource.mock) {
      return food.servingLabel;
    }

    // Preserve existing mock food translations.

    return switch (food.id) {
      'food_chicken_breast' ||
      'food_tuna_water' ||
      'food_white_rice' ||
      'food_brown_rice' ||
      'food_broccoli' =>
          l10n.servingAmount(amount),

      'food_boiled_egg' =>
      l10n.oneLargeServing,

      'food_protein_oatmeal' ||
      'food_salad' =>
          l10n.bowlServing(amount),

      'food_sweet_potato' =>
          l10n.mediumServing(amount),

      'food_banana' =>
          l10n.oneMediumServing(amount),

      _ => food.servingLabel,
    };
  }

  // Translate existing food details errors.

  static String detailsError(
      AppLocalizations l10n,
      String? message,
      ) {
    return switch (message) {
      'Food item could not be found.' =>
      l10n.foodNotFound,

      'Failed to load food details.' =>
      l10n.failedToLoadFoodDetails,

      'Failed to add food to meal.' =>
      l10n.failedToAddFood,

      _ => l10n.somethingWentWrong,
    };
  }
}
