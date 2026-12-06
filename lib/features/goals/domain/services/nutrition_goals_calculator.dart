
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/personalization/domain/entities/personalization_profile.dart';

class NutritionGoalsCalculator {
  const NutritionGoalsCalculator();

  bool canCalculate(PersonalizationProfile profile) {
    final weight = profile.weightKg.toDouble();
    final height = profile.heightCm.toDouble();

    return profile.age >= 19 &&
        profile.age <= 78 &&
        weight.isFinite &&
        height.isFinite &&
        weight > 0 &&
        height > 0;
  }

  double? calculateBmr(
      PersonalizationProfile profile,
      ) {
    if (!canCalculate(profile)) {
      return null;
    }

    final weight = profile.weightKg.toDouble();
    final height = profile.heightCm.toDouble();

    final genderFactor =
    profile.gender == Gender.male ? 5 : -161;

    final bmr =
        (10 * weight) +
            (6.25 * height) -
            (5 * profile.age) +
            genderFactor;

    if (!bmr.isFinite || bmr <= 0) {
      return null;
    }

    return bmr;
  }

  double activityMultiplier(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => 1.2,
      ActivityLevel.light => 1.375,
      ActivityLevel.moderate => 1.55,
      ActivityLevel.high => 1.725,
      ActivityLevel.veryHigh => 1.9,
    };
  }

  double? calculateTdee(
      PersonalizationProfile profile,
      ) {
    final bmr = calculateBmr(profile);

    if (bmr == null) {
      return null;
    }

    final tdee =
        bmr * activityMultiplier(profile.activityLevel);

    if (!tdee.isFinite || tdee <= 0) {
      return null;
    }

    return tdee;
  }

  double? calculateBmi(
      PersonalizationProfile profile,
      ) {
    if (!canCalculate(profile)) {
      return null;
    }

    final heightMeters =
        profile.heightCm.toDouble() / 100;

    final bmi =
        profile.weightKg.toDouble() /
            (heightMeters * heightMeters);

    if (!bmi.isFinite || bmi <= 0) {
      return null;
    }

    return bmi;
  }

  UserGoalsEntity? calculateInitialGoals(
      PersonalizationProfile profile, {
        required bool confirmedGeneralAdultUse,
        required int dailyWaterMl,
      }) {
    if (!confirmedGeneralAdultUse ||
        !canCalculate(profile) ||
        dailyWaterMl <= 0) {
      return null;
    }

    final tdee = calculateTdee(profile);
    final bmi = calculateBmi(profile);

    if (tdee == null || bmi == null) {
      return null;
    }

    // Weight-change targets require a separate policy.
    if (profile.goal != FitnessGoal.maintainWeight) {
      return null;
    }

    // Avoid automatic targets for underweight profiles.
    if (bmi < 18.5) {
      return null;
    }

    // Specialized diets require separate calculations.
    if (profile.dietType == DietType.keto ||
        profile.dietType == DietType.lowCarb) {
      return null;
    }

    final calories = tdee.round();

    final proteinGrams =
    (calories * 0.25 / 4).round();

    final carbsGrams =
    (calories * 0.45 / 4).round();

    final fatGrams =
    (calories * 0.30 / 9).round();

    final targetWeight =
    (profile.targetWeightKg ?? profile.weightKg)
        .toDouble();

    if (!targetWeight.isFinite ||
        targetWeight <= 0 ||
        calories <= 0 ||
        proteinGrams <= 0 ||
        carbsGrams <= 0 ||
        fatGrams <= 0) {
      return null;
    }

    final heightMeters =
        profile.heightCm.toDouble() / 100;

    final targetBmi =
        targetWeight / (heightMeters * heightMeters);

    if (targetBmi < 18.5) {
      return null;
    }

    return UserGoalsEntity(
      dailyCalories: calories,
      dailyProteinGrams: proteinGrams,
      dailyCarbsGrams: carbsGrams,
      dailyFatGrams: fatGrams,
      dailyWaterMl: dailyWaterMl,
      targetWeightKg: targetWeight,
      goalType: profile.goal.name,
    );
  }
}
