
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/personalization/domain/entities/personalization_profile.dart';
import 'package:nutrivision/features/personalization/presentation/cubit/personalization_state.dart';

void main() {
  const profile = PersonalizationState(
    status: PersonalizationStatus.editing,
    gender: Gender.male,
    age: '25',
    height: '175',
    weight: '80',
    goal: FitnessGoal.maintainWeight,
    activityLevel: ActivityLevel.moderate,
  );

  group('Personalization Nutrition Goals', () {
    test('automatic goals are available for supported profile', () {
      expect(profile.automaticGoalsAvailable, isTrue);
    });

    test('automatic goals are disabled by default', () {
      expect(profile.automaticGoalsEnabled, isFalse);
      expect(profile.step2Valid, isTrue);
    });

    test('confirmation requires a valid water target', () {
      final state = profile.copyWith(
        confirmedGeneralAdultUse: true,
      );

      expect(state.automaticGoalsEnabled, isTrue);
      expect(state.dailyWaterValid, isFalse);
      expect(state.step2Valid, isFalse);
    });

    test('accepts valid water target in liters', () {
      final state = profile.copyWith(
        confirmedGeneralAdultUse: true,
        dailyWater: '2.5',
      );

      expect(state.dailyWaterMl, 2500);
      expect(state.step2Valid, isTrue);
    });

    test('supports Arabic water input', () {
      final state = profile.copyWith(
        dailyWater: '٢٫٥',
      );

      expect(state.dailyWaterMl, 2500);
    });

    test('supports Persian digits', () {
      final state = profile.copyWith(
        dailyWater: '۲٫۵',
      );

      expect(state.dailyWaterMl, 2500);
    });

    test('supports decimal comma', () {
      final state = profile.copyWith(
        dailyWater: '2,5',
      );

      expect(state.dailyWaterMl, 2500);
    });

    test('rejects water values outside input range', () {
      for (final value in [
        '0',
        '-1',
        '0.4',
        '4.1',
        '20',
        'NaN',
        'Infinity',
        'abc',
      ]) {
        expect(
          profile.copyWith(
            dailyWater: value,
          ).dailyWaterMl,
          isNull,
        );
      }
    });

    test('accepts water input boundaries', () {
      expect(
        profile.copyWith(
          dailyWater: '0.5',
        ).dailyWaterMl,
        500,
      );

      expect(
        profile.copyWith(
          dailyWater: '4',
        ).dailyWaterMl,
        4000,
      );
    });

    test('does not enable automatic goals for minors', () {
      final state = profile.copyWith(
        age: '17',
        confirmedGeneralAdultUse: true,
      );

      expect(state.automaticGoalsAvailable, isFalse);
      expect(state.automaticGoalsEnabled, isFalse);
    });

    test('does not enable automatic weight loss goals', () {
      final state = profile.copyWith(
        goal: FitnessGoal.loseWeight,
        targetWeight: '75',
        confirmedGeneralAdultUse: true,
      );

      expect(state.automaticGoalsEnabled, isFalse);
      expect(state.step2Valid, isTrue);
    });

    test('does not enable automatic weight gain goals', () {
      final state = profile.copyWith(
        goal: FitnessGoal.gainWeight,
        targetWeight: '85',
        confirmedGeneralAdultUse: true,
      );

      expect(state.automaticGoalsEnabled, isFalse);
      expect(state.step2Valid, isTrue);
    });

    test('does not enable automatic keto goals', () {
      final state = profile.copyWith(
        dietType: DietType.keto,
        confirmedGeneralAdultUse: true,
      );

      expect(state.automaticGoalsEnabled, isFalse);
    });

    test('user can opt out without entering water target', () {
      final state = profile.copyWith(
        confirmedGeneralAdultUse: false,
        dailyWater: '',
      );

      expect(state.step2Valid, isTrue);
    });
  });
}
