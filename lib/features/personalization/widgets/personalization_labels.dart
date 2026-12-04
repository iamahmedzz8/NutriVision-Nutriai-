import 'package:nutrivision/l10n/app_localizations.dart';

import '../domain/entities/personalization_profile.dart';


const allergyOptions = [
  'peanuts', 'treeNuts', 'milk', 'eggs', 'gluten', 'fish', 'shellfish',
];
const dislikedOptions = ['mushrooms', 'onions', 'seafood', 'liver', 'spicy'];
const restrictionOptions = [
  'lactoseFree', 'glutenFree', 'lowSodium', 'lowSugar',
];

extension PersonalizationLabels on AppLocalizations {
  String genderLabel(Gender g) =>
      g == Gender.male ? persMale : persFemale;

  String goalLabel(FitnessGoal g) => switch (g) {
    FitnessGoal.loseWeight => persGoalLose,
    FitnessGoal.maintainWeight => persGoalMaintain,
    FitnessGoal.gainWeight => persGoalGain,
  };

  String activityLabel(ActivityLevel a) => switch (a) {
    ActivityLevel.sedentary => persActivitySedentary,
    ActivityLevel.light => persActivityLight,
    ActivityLevel.moderate => persActivityModerate,
    ActivityLevel.high => persActivityHigh,
    ActivityLevel.veryHigh => persActivityVeryHigh,
  };

  String activityHint(ActivityLevel a) => switch (a) {
    ActivityLevel.sedentary => persActivitySedentaryHint,
    ActivityLevel.light => persActivityLightHint,
    ActivityLevel.moderate => persActivityModerateHint,
    ActivityLevel.high => persActivityHighHint,
    ActivityLevel.veryHigh => persActivityVeryHighHint,
  };

  String dietLabel(DietType d) => switch (d) {
    DietType.none => persDietNone,
    DietType.vegetarian => persDietVegetarian,
    DietType.vegan => persDietVegan,
    DietType.keto => persDietKeto,
    DietType.lowCarb => persDietLowCarb,
    DietType.halal => persDietHalal,
  };

  String allergyLabel(String k) => switch (k) {
    'peanuts' => persPeanuts,
    'treeNuts' => persTreeNuts,
    'milk' => persMilk,
    'eggs' => persEggs,
    'gluten' => persGluten,
    'fish' => persFish,
    'shellfish' => persShellfish,
    _ => k,
  };

  String dislikedLabel(String k) => switch (k) {
    'mushrooms' => persMushrooms,
    'onions' => persOnions,
    'seafood' => persSeafood,
    'liver' => persLiver,
    'spicy' => persSpicy,
    _ => k,
  };

  String restrictionLabel(String k) => switch (k) {
    'lactoseFree' => persLactoseFree,
    'glutenFree' => persGlutenFree,
    'lowSodium' => persLowSodium,
    'lowSugar' => persLowSugar,
    _ => k,
  };
}