
import 'package:nutrivision/l10n/app_localizations.dart';

class RecipeLocalization {
  RecipeLocalization._();

  static const _chickenId =
      'recipe_lemon_herb_chicken_bowl';

  static const _tunaId =
      'recipe_tuna_potato_bowl';

  static String title(
      AppLocalizations l10n,
      String id,
      String originalTitle,
      ) {
    return switch ((id, originalTitle)) {
      (_chickenId, 'Lemon Herb Chicken Bowl') =>
      l10n.lemonHerbChickenBowl,

      (_tunaId, 'Tuna Potato Bowl') =>
      l10n.tunaPotatoBowl,

      _ => originalTitle,
    };
  }

  static String description(
      AppLocalizations l10n,
      String id,
      String originalDescription,
      ) {
    return switch ((id, originalDescription)) {
      (
      _chickenId,
      'High-protein grilled chicken bowl tossed with zesty lemon, herbs, and steamed rice.'
      ) =>
      l10n.lemonChickenDescription,

      (
      _tunaId,
      'Balanced high-protein dinner pairing flaky tuna with roasted sweet potato and greens.'
      ) =>
      l10n.tunaPotatoDescription,

      _ => originalDescription,
    };
  }

  static String ingredient(
      AppLocalizations l10n,
      String id,
      String originalIngredient,
      ) {
    return switch ((id, originalIngredient)) {
      (_chickenId, '200g Chicken breast') =>
      l10n.recipeChickenIngredient1,

      (_chickenId, '150g Cooked rice') =>
      l10n.recipeChickenIngredient2,

      (_chickenId, '1 Lemon, juiced') =>
      l10n.recipeChickenIngredient3,

      (_tunaId, '150g Tuna in water') =>
      l10n.recipeTunaIngredient1,

      (_tunaId, '150g Baked sweet potato') =>
      l10n.recipeTunaIngredient2,

      (_tunaId, '100g Steamed broccoli') =>
      l10n.recipeTunaIngredient3,

      _ => originalIngredient,
    };
  }

  static String step(
      AppLocalizations l10n,
      String id,
      String originalStep,
      ) {
    return switch ((id, originalStep)) {
      (
      _chickenId,
      'Season chicken with lemon and herbs.'
      ) =>
      l10n.recipeChickenStep1,

      (
      _chickenId,
      'Grill 6 min each side.'
      ) =>
      l10n.recipeChickenStep2,

      (
      _chickenId,
      'Serve over rice with salad.'
      ) =>
      l10n.recipeChickenStep3,

      (
      _tunaId,
      'Roast cubed sweet potato until tender.'
      ) =>
      l10n.recipeTunaStep1,

      (
      _tunaId,
      'Drain tuna and flake with lemon juice.'
      ) =>
      l10n.recipeTunaStep2,

      (
      _tunaId,
      'Assemble bowl with steamed broccoli.'
      ) =>
      l10n.recipeTunaStep3,

      _ => originalStep,
    };
  }

  static String difficulty(
      AppLocalizations l10n,
      String originalDifficulty,
      ) {
    return switch (
    originalDifficulty.trim().toLowerCase()
    ) {
      'easy' => l10n.difficultyEasy,
      'medium' => l10n.difficultyMedium,
      'hard' => l10n.difficultyHard,
      _ => originalDifficulty,
    };
  }

  static String prepTime(
      AppLocalizations l10n,
      String originalTime,
      ) {
    final match = RegExp(
      r'^\s*(\d+)\s*(?:m|min|mins|minute|minutes)\s*$',
      caseSensitive: false,
    ).firstMatch(originalTime);

    if (match == null) return originalTime;

    final minutes = int.tryParse(match.group(1)!);

    if (minutes == null) return originalTime;

    return l10n.minutesShort(minutes);
  }
}
