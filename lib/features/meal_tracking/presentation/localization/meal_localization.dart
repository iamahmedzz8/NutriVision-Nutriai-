
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/l10n/app_localizations.dart';

class MealLocalization {
  MealLocalization._();

  static String nameById(
      AppLocalizations l10n,
      String id,
      String originalName,
      ) {
    if (id == 'meal_grilled_chicken_bowl' &&
        originalName == 'Grilled Chicken Bowl') {
      return l10n.grilledChickenBowl;
    }

    if (id == 'meal_protein_oatmeal_breakfast' &&
        originalName == 'Protein Oatmeal Bowl') {
      return l10n.proteinOatmealBowl;
    }

    if (id == 'meal_plan_recipe_lemon_herb_chicken_bowl' &&
        originalName == 'Lemon Herb Chicken Bowl') {
      return l10n.lemonHerbChickenBowl;
    }

    if (id == 'meal_plan_recipe_tuna_potato_bowl' &&
        originalName == 'Tuna Potato Bowl') {
      return l10n.tunaPotatoBowl;
    }

    // Preserve custom meal names.
    return originalName;
  }

  static String type(
      AppLocalizations l10n,
      String originalType,
      ) {
    return switch (
    originalType.trim().toLowerCase()
    ) {
      'breakfast' => l10n.breakfast,
      'lunch' => l10n.lunch,
      'dinner' => l10n.dinner,
      'snack' || 'snacks' => l10n.snacks,
      'planned meal' => l10n.plannedMeal,
      _ => originalType,
    };
  }

  static String time(
      AppLocalizations l10n,
      String originalTime,
      ) {
    if (originalTime.trim().toLowerCase() == 'today') {
      return l10n.today;
    }

    final match = RegExp(
      r'^\s*(\d{1,2}):(\d{2})\s*(AM|PM)\s*$',
      caseSensitive: false,
    ).firstMatch(originalTime);

    if (match == null) return originalTime;

    final hours = int.tryParse(match.group(1)!);
    final minutes = int.tryParse(match.group(2)!);

    if (hours == null ||
        minutes == null ||
        hours < 1 ||
        hours > 12 ||
        minutes < 0 ||
        minutes > 59) {
      return originalTime;
    }

    final hourFormat = NumberFormat(
      '0',
      l10n.localeName,
    );

    final minuteFormat = NumberFormat(
      '00',
      l10n.localeName,
    );

    final period =
    match.group(3)!.toUpperCase() == 'AM'
        ? l10n.amShort
        : l10n.pmShort;

    return '${hourFormat.format(hours)}:'
        '${minuteFormat.format(minutes)} $period';
  }
}
