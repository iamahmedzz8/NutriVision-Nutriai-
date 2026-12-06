
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';

import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';

import 'package:nutrivision/features/meal_history/cubit/history_cubit.dart';
import 'package:nutrivision/features/meal_history/cubit/history_state.dart';

import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/repositories/meal_repository_impl.dart';

import 'package:nutrivision/features/progress/cubit/progress_cubit.dart';
import 'package:nutrivision/features/progress/cubit/progress_state.dart';

import 'package:nutrivision/features/weight/data/datasources/weight_remote_data_source.dart';
import 'package:nutrivision/features/weight/data/repositories/weight_repository_impl.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;

  late GoalsRepositoryImpl goalsRepository;
  late MealRepositoryImpl mealRepository;
  late MealFirestoreDataSource mealDataSource;
  late WeightRepositoryImpl weightRepository;

  late HistoryCubit historyCubit;
  late ProgressCubit progressCubit;

  const uid = 'goals_synchronization_user';

  const initialGoals = UserGoalsEntity(
    dailyCalories: 2200,
    dailyProteinGrams: 140,
    dailyCarbsGrams: 250,
    dailyFatGrams: 70,
    dailyWaterMl: 2500,
    targetWeightKg: 75,
    goalType: 'maintainWeight',
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();

    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid),
    );

    goalsRepository = GoalsRepositoryImpl(
      remoteDataSource: GoalsRemoteDataSource(
        firestore: firestore,
        auth: auth,
      ),
    );

    mealDataSource = MealFirestoreDataSource(
      firestore: firestore,
      auth: auth,
    );

    mealRepository = MealRepositoryImpl(
      mockDataSource: MealMockDataSource(
        foodDataSource: FoodMockDataSource(),
      ),
      remote: mealDataSource,
    );

    weightRepository = WeightRepositoryImpl(
      remoteDataSource: WeightRemoteDataSource(
        firestore: firestore,
        auth: auth,
      ),
    );

    historyCubit = HistoryCubit(
      mealRepository: mealRepository,
      goalsRepository: goalsRepository,
    );

    progressCubit = ProgressCubit(
      mealRepository: mealRepository,
      goalsRepository: goalsRepository,
      mealDataSource: mealDataSource,
      weightRepository: weightRepository,
    );
  });

  tearDown(() async {
    await historyCubit.close();
    await progressCubit.close();
  });

  group('Goals Synchronization', () {
    test('history loads saved daily calorie target',
            () async {
          await goalsRepository.saveGoals(initialGoals);

          final loaded = historyCubit.stream
              .where((state) => state is HistoryLoaded)
              .cast<HistoryLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await historyCubit.load(HistoryPeriod.today);

          final state = await loaded;

          expect(state.targetCalories, 2200);
        });

    test('history updates when calorie target changes',
            () async {
          await goalsRepository.saveGoals(initialGoals);

          final initial = historyCubit.stream
              .where((state) => state is HistoryLoaded)
              .cast<HistoryLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await historyCubit.load(HistoryPeriod.today);

          expect((await initial).targetCalories, 2200);

          final updated = historyCubit.stream
              .where(
                (state) =>
            state is HistoryLoaded &&
                state.targetCalories == 2500,
          )
              .cast<HistoryLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await goalsRepository.saveGoals(
            initialGoals.copyWith(dailyCalories: 2500),
          );

          expect((await updated).targetCalories, 2500);
        });

    test('weekly history uses updated weekly target',
            () async {
          await goalsRepository.saveGoals(initialGoals);

          final initial = historyCubit.stream
              .where((state) => state is HistoryLoaded)
              .cast<HistoryLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await historyCubit.load(HistoryPeriod.week);

          expect((await initial).targetCalories, 15400);

          final updated = historyCubit.stream
              .where(
                (state) =>
            state is HistoryLoaded &&
                state.targetCalories == 17500,
          )
              .cast<HistoryLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await goalsRepository.saveGoals(
            initialGoals.copyWith(dailyCalories: 2500),
          );

          expect((await updated).targetCalories, 17500);
        });

    test('progress loads saved weight logs', () async {
      await goalsRepository.saveGoals(initialGoals);

      final now = DateTime.now();

      await weightRepository.addWeightLog(
        80,
        now.subtract(const Duration(days: 1)),
      );

      await weightRepository.addWeightLog(79, now);

      final loaded = progressCubit.stream
          .where((state) => state is ProgressLoaded)
          .cast<ProgressLoaded>()
          .first
          .timeout(const Duration(seconds: 5));

      await progressCubit.load(ProgressPeriod.weekly);

      final state = await loaded;

      expect(state.weightPoints, [80.0, 79.0]);
    });

    test('progress updates when water target changes',
            () async {
          await goalsRepository.saveGoals(initialGoals);

          final dayId =
          MealFirestoreDataSource.dayId(DateTime.now());

          await mealDataSource.addWater(dayId, 1000);

          final initial = progressCubit.stream
              .where((state) => state is ProgressLoaded)
              .cast<ProgressLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await progressCubit.load(ProgressPeriod.weekly);

          final initialState = await initial;

          expect(initialState.waterLiters, 1.0);
          expect(
            initialState.waterProgress,
            closeTo(0.4, 0.001),
          );

          final updated = progressCubit.stream
              .where(
                (state) =>
            state is ProgressLoaded &&
                (state.waterProgress - 0.5).abs() <
                    0.001,
          )
              .cast<ProgressLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await goalsRepository.saveGoals(
            initialGoals.copyWith(dailyWaterMl: 2000),
          );

          final updatedState = await updated;

          expect(updatedState.waterLiters, 1.0);
          expect(
            updatedState.waterProgress,
            closeTo(0.5, 0.001),
          );
        });

    test('progress updates after adding a weight log',
            () async {
          await goalsRepository.saveGoals(initialGoals);

          final initial = progressCubit.stream
              .where((state) => state is ProgressLoaded)
              .cast<ProgressLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await progressCubit.load(ProgressPeriod.weekly);

          expect((await initial).weightPoints, isEmpty);

          final updated = progressCubit.stream
              .where(
                (state) =>
            state is ProgressLoaded &&
                state.weightPoints.isNotEmpty,
          )
              .cast<ProgressLoaded>()
              .first
              .timeout(const Duration(seconds: 5));

          await progressCubit.addWeight(78.5);

          expect((await updated).weightPoints, [78.5]);

          final logs = await weightRepository.getWeightLogs();

          expect(logs.length, 1);
          expect(logs.first.weightKg, 78.5);
        });

    test('history rejects loading after sign out',
            () async {
          await auth.signOut();

          final error = historyCubit.stream
              .where((state) => state is HistoryError)
              .first
              .timeout(const Duration(seconds: 5));

          await historyCubit.load(HistoryPeriod.today);

          expect(await error, isA<HistoryError>());
        });

    test('progress rejects loading after sign out',
            () async {
          await auth.signOut();

          final error = progressCubit.stream
              .where((state) => state is ProgressError)
              .first
              .timeout(const Duration(seconds: 5));

          await progressCubit.load(ProgressPeriod.weekly);

          expect(await error, isA<ProgressError>());
        });
  });
}
