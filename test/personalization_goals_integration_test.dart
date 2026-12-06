
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/services/nutrition_goals_calculator.dart';
import 'package:nutrivision/features/goals/domain/usecases/ensure_user_goals_usecase.dart';

import 'package:nutrivision/features/personalization/data/datasources/personalization_remote_data_source.dart';
import 'package:nutrivision/features/personalization/data/repositories/personalization_repository_impl.dart';
import 'package:nutrivision/features/personalization/domain/entities/personalization_profile.dart';
import 'package:nutrivision/features/personalization/domain/usecases/get_personalization.dart';
import 'package:nutrivision/features/personalization/domain/usecases/save_personalization.dart';
import 'package:nutrivision/features/personalization/presentation/cubit/personalization_cubit.dart';
import 'package:nutrivision/features/personalization/presentation/cubit/personalization_state.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;

  late GoalsRepositoryImpl goalsRepository;

  late PersonalizationRepositoryImpl
  personalizationRepository;

  late SavePersonalization savePersonalization;

  late PersonalizationCubit cubit;

  const uid = 'personalization_goals_user';

  const profile = PersonalizationProfile(
    gender: Gender.male,
    age: 25,
    heightCm: 175,
    weightKg: 80,
    goal: FitnessGoal.maintainWeight,
    activityLevel: ActivityLevel.moderate,
    dietType: DietType.none,
    onboardingCompleted: true,
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();

    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid),
    );

    personalizationRepository =
        PersonalizationRepositoryImpl(
          PersonalizationRemoteDataSource(firestore),
          auth,
        );

    goalsRepository = GoalsRepositoryImpl(
      remoteDataSource: GoalsRemoteDataSource(
        firestore: firestore,
        auth: auth,
      ),
    );

    savePersonalization = SavePersonalization(
      personalizationRepository,
      calculator: const NutritionGoalsCalculator(),
      ensureUserGoals: EnsureUserGoalsUsecase(
        goalsRepository,
      ),
    );

    cubit = PersonalizationCubit(
      GetPersonalization(
        personalizationRepository,
      ),
      savePersonalization,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> fillProfile() async {
    await cubit.load();

    cubit.setGender(Gender.male);
    cubit.setAge('25');
    cubit.setHeight('175');
    cubit.setWeight('80');

    cubit.next();

    cubit.setGoal(FitnessGoal.maintainWeight);

    cubit.setActivity(
      ActivityLevel.moderate,
    );

    cubit.setDiet(DietType.none);
  }

  group('Personalization Goals Integration', () {
    test('saves profile and creates nutrition goals', () async {
      await savePersonalization(
        profile,
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      final savedProfile =
      await personalizationRepository.getProfile();

      final goals =
      await goalsRepository.getGoals();

      expect(savedProfile, isNotNull);
      expect(savedProfile!.onboardingCompleted, isTrue);

      expect(goals, isNotNull);
      expect(goals!.dailyCalories, 2749);
      expect(goals.dailyProteinGrams, 172);
      expect(goals.dailyCarbsGrams, 309);
      expect(goals.dailyFatGrams, 92);
      expect(goals.dailyWaterMl, 2500);
      expect(goals.targetWeightKg, 80);
    });

    test('saves profile without goals when user opts out',
            () async {
          await savePersonalization(profile);

          expect(
            await personalizationRepository.getProfile(),
            isNotNull,
          );

          expect(
            await goalsRepository.getGoals(),
            isNull,
          );
        });

    test('preserves existing manually saved goals', () async {
      const existingGoals = UserGoalsEntity(
        dailyCalories: 2400,
        dailyProteinGrams: 150,
        dailyCarbsGrams: 270,
        dailyFatGrams: 80,
        dailyWaterMl: 3000,
        targetWeightKg: 78,
        goalType: 'maintainWeight',
      );

      await goalsRepository.saveGoals(
        existingGoals,
      );

      await savePersonalization(
        profile,
        confirmedGeneralAdultUse: true,
        dailyWaterMl: 2500,
      );

      final saved =
      await goalsRepository.getGoals();

      expect(saved!.dailyCalories, 2400);
      expect(saved.dailyWaterMl, 3000);
      expect(saved.targetWeightKg, 78);
    });

    test('does not create goals without a water target',
            () async {
          await savePersonalization(
            profile,
            confirmedGeneralAdultUse: true,
          );

          expect(
            await personalizationRepository.getProfile(),
            isNotNull,
          );

          expect(
            await goalsRepository.getGoals(),
            isNull,
          );
        });

    test('cubit submits profile with automatic goals',
            () async {
          await fillProfile();

          cubit.setConfirmedGeneralAdultUse(true);
          cubit.setDailyWater('2.5');

          await cubit.submit();

          expect(
            cubit.state.status,
            PersonalizationStatus.completed,
          );

          final goals =
          await goalsRepository.getGoals();

          expect(goals, isNotNull);
          expect(goals!.dailyCalories, 2749);
          expect(goals.dailyWaterMl, 2500);
        });

    test('cubit can complete setup without automatic goals',
            () async {
          await fillProfile();

          await cubit.submit();

          expect(
            cubit.state.status,
            PersonalizationStatus.completed,
          );

          expect(
            await goalsRepository.getGoals(),
            isNull,
          );
        });

    test('changing body information resets confirmation',
            () async {
          await fillProfile();

          cubit.setConfirmedGeneralAdultUse(true);

          expect(
            cubit.state.automaticGoalsEnabled,
            isTrue,
          );

          cubit.setWeight('82');

          expect(
            cubit.state.confirmedGeneralAdultUse,
            isFalse,
          );

          expect(
            cubit.state.automaticGoalsEnabled,
            isFalse,
          );
        });

    test('changing diet resets confirmation', () async {
      await fillProfile();

      cubit.setConfirmedGeneralAdultUse(true);

      cubit.setDiet(DietType.keto);

      expect(
        cubit.state.confirmedGeneralAdultUse,
        isFalse,
      );

      expect(
        cubit.state.automaticGoalsAvailable,
        isFalse,
      );

      cubit.setDiet(DietType.none);

      expect(
        cubit.state.automaticGoalsEnabled,
        isFalse,
      );
    });

    test('invalid water target prevents submission',
            () async {
          await fillProfile();

          cubit.setConfirmedGeneralAdultUse(true);
          cubit.setDailyWater('20');

          await cubit.submit();

          expect(
            cubit.state.status,
            PersonalizationStatus.editing,
          );

          expect(cubit.state.showErrors, isTrue);

          expect(
            await personalizationRepository.getProfile(),
            isNull,
          );

          expect(
            await goalsRepository.getGoals(),
            isNull,
          );
        });

    test('sign out prevents profile and goals creation',
            () async {
          await auth.signOut();

          await expectLater(
            savePersonalization(
              profile,
              confirmedGeneralAdultUse: true,
              dailyWaterMl: 2500,
            ),
            throwsA(isA<StateError>()),
          );

          final userDocument = await firestore
              .collection('users')
              .doc(uid)
              .get();

          final goalsDocument = await firestore
              .collection('users')
              .doc(uid)
              .collection('goals')
              .doc('current')
              .get();

          expect(userDocument.exists, isFalse);
          expect(goalsDocument.exists, isFalse);
        });
  });
}
