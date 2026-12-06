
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
    ActivityLevel activity = ActivityLevel.moderate,
  }) {
    return PersonalizationProfile(
      gender: gender,
      age: age,
      heightCm: height,
      weightKg: weight,
      goal: FitnessGoal.maintainWeight,
      activityLevel: activity,
      dietType: DietType.none,
      onboardingCompleted: true,
    );
  }

  group('NutritionGoalsCalculator', () {
    test('accepts supported adult profile', () {
      expect(
        calculator.canCalculate(createProfile()),
        isTrue,
      );
    });

    test('calculates male BMR correctly', () {
      final result = calculator.calculateBmr(
        createProfile(),
      );

      expect(result, closeTo(1773.75, 0.01));
    });

    test('calculates female BMR correctly', () {
      final result = calculator.calculateBmr(
        createProfile(gender: Gender.female),
      );

      expect(result, closeTo(1607.75, 0.01));
    });

    test('calculates TDEE correctly', () {
      final result = calculator.calculateTdee(
        createProfile(),
      );

      expect(result, closeTo(2749.3125, 0.01));
    });

    test('returns correct activity multipliers', () {
      expect(
        calculator.activityMultiplier(
          ActivityLevel.sedentary,
        ),
        1.2,
      );

      expect(
        calculator.activityMultiplier(
          ActivityLevel.light,
        ),
        1.375,
      );

      expect(
        calculator.activityMultiplier(
          ActivityLevel.moderate,
        ),
        1.55,
      );

      expect(
        calculator.activityMultiplier(
          ActivityLevel.high,
        ),
        1.725,
      );

      expect(
        calculator.activityMultiplier(
          ActivityLevel.veryHigh,
        ),
        1.9,
      );
    });

    test('rejects underage profile', () {
      final profile = createProfile(age: 17);

      expect(calculator.canCalculate(profile), isFalse);
      expect(calculator.calculateBmr(profile), isNull);
      expect(calculator.calculateTdee(profile), isNull);
    });

    test('rejects unsupported older age', () {
      final profile = createProfile(age: 79);

      expect(calculator.canCalculate(profile), isFalse);
      expect(calculator.calculateBmr(profile), isNull);
    });

    test('accepts supported age boundaries', () {
      expect(
        calculator.canCalculate(createProfile(age: 19)),
        isTrue,
      );

      expect(
        calculator.canCalculate(createProfile(age: 78)),
        isTrue,
      );
    });

    test('rejects zero weight', () {
      expect(
        calculator.calculateBmr(createProfile(weight: 0)),
        isNull,
      );
    });

    test('rejects negative weight', () {
      expect(
        calculator.calculateBmr(createProfile(weight: -80)),
        isNull,
      );
    });

    test('rejects zero height', () {
      expect(
        calculator.calculateBmr(createProfile(height: 0)),
        isNull,
      );
    });

    test('rejects NaN weight', () {
      expect(
        calculator.calculateBmr(
          createProfile(weight: double.nan),
        ),
        isNull,
      );
    });

    test('rejects infinite height', () {
      expect(
        calculator.calculateBmr(
          createProfile(height: double.infinity),
        ),
        isNull,
      );
    });
  });
}
