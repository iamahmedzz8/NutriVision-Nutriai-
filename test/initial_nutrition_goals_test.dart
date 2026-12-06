
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/domain/services/nutrition_goals_calculator.dart';
import 'package:nutrivision/features/personalization/domain/entities/personalization_profile.dart';

void main() {
  const calculator = NutritionGoalsCalculator();

  PersonalizationProfile createProfile({
    Gender gender = Gender.male,
    int age = 25,
    num weight = 80,
    num height = 175,
    num? targetWeight,
    FitnessGoal goal = FitnessGoal.maintainWeight,
    ActivityLevel activity = ActivityLevel.moderate,
    DietType diet = DietType.none,
  }) {
    return PersonalizationProfile(
      gender: gender,
      age: age,
      heightCm: height,
      weightKg: weight,
      targetWeightKg: targetWeight,
      goal: goal,
      activityLevel: activity,
      dietType: diet,
      onboardingCompleted: true,
    );
  }

  group('Initial Nutrition Goals', () {
    test('calculates BMI correctly', () {
      final bmi = calculator.calculateBmi(
        createProfile(),
      );

      expect(bmi, closeTo(26.1224, 0.001));
    });

    test('calculates initial maintenance goals', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNotNull);
      expect(goals!.dailyCalories, 2749);
      expect(goals.dailyProteinGrams, 172);
      expect(goals.dailyCarbsGrams, 309);
      expect(goals.dailyFatGrams, 92);
      expect(goals.dailyWaterMl, 2500);
      expect(goals.targetWeightKg, 80);
      expect(goals.goalType, 'maintainWeight');
    });

    test('preserves provided target weight', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(targetWeight: 79),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNotNull);
      expect(goals!.targetWeightKg, 79);
    });

    test('requires adult use confirmation', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(),
        confirmedGeneralAdultUse: false,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects underage profiles', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(age: 17),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects unsupported older profiles', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(age: 79),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('does not automatically calculate weight loss goals', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(
          goal: FitnessGoal.loseWeight,
        ),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('does not automatically calculate weight gain goals', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(
          goal: FitnessGoal.gainWeight,
        ),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects underweight profiles', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(weight: 45),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects underweight target', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(targetWeight: 40),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects automatic keto macro distribution', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(diet: DietType.keto),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects automatic low-carb macro distribution', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(diet: DietType.lowCarb),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('rejects invalid water target', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 0,
      );

      expect(goals, isNull);
    });

    test('rejects non-finite target weight', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(targetWeight: double.nan),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      expect(goals, isNull);
    });

    test('macro calories match total within rounding tolerance', () {
      final goals = calculator.calculateInitialGoals(
        createProfile(),
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      )!;

      final macroCalories =
          goals.dailyProteinGrams * 4 +
              goals.dailyCarbsGrams * 4 +
              goals.dailyFatGrams * 9;

      expect(
        macroCalories,
        closeTo(goals.dailyCalories, 10),
      );
    });
  });
}
