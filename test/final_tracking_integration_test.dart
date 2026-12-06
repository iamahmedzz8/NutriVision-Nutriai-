
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';

import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';


import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/repositories/meal_repository_impl.dart';

import 'package:nutrivision/features/meal_history/cubit/history_cubit.dart';
import 'package:nutrivision/features/meal_history/cubit/history_state.dart';

import 'package:nutrivision/features/progress/cubit/progress_cubit.dart';
import 'package:nutrivision/features/progress/cubit/progress_state.dart';

import 'package:nutrivision/features/weight/data/datasources/weight_remote_data_source.dart';
import 'package:nutrivision/features/weight/data/repositories/weight_repository_impl.dart';

// ============================================================
// Test helpers
// ============================================================

const _uid = 'final_tracking_test_user';

const _timeout = Duration(seconds: 5);

UserGoalsEntity _makeGoals({
  int calories = 2200,
  int protein = 140,
  int waterMl = 2500,
}) {
  return UserGoalsEntity(
    dailyCalories: calories,
    dailyProteinGrams: protein,
    dailyCarbsGrams: 250,
    dailyFatGrams: 70,
    dailyWaterMl: waterMl,
    targetWeightKg: 80,
    goalType: 'maintainWeight',
  );
}

void main() {
  late FakeFirebaseFirestore firestore;

  late MockFirebaseAuth auth;

  late GoalsRepositoryImpl goalsRepository;

  late MealFirestoreDataSource mealDataSource;

  late MealRepositoryImpl mealRepository;

  late WeightRepositoryImpl weightRepository;

  late HistoryCubit historyCubit;

  late ProgressCubit progressCubit;

  setUp(() {
    firestore = FakeFirebaseFirestore();

    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(
        uid: _uid,
        email: 'tracking@example.com',
      ),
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

  // ==========================================================
  // History helpers
  // ==========================================================

  Future<HistoryLoaded> loadHistory(
      HistoryPeriod period,
      ) async {
    final result = historyCubit.stream
        .where((state) => state is HistoryLoaded)
        .cast<HistoryLoaded>()
        .first
        .timeout(_timeout);

    await historyCubit.load(period);

    return result;
  }

  // ==========================================================
  // Progress helpers
  // ==========================================================

  Future<ProgressLoaded> loadProgress(
      ProgressPeriod period,
      ) async {
    final result = progressCubit.stream
        .where((state) => state is ProgressLoaded)
        .cast<ProgressLoaded>()
        .first
        .timeout(_timeout);

    await progressCubit.load(period);

    return result;
  }

  Future<void> deleteGoals() async {
    await firestore
        .collection('users')
        .doc(_uid)
        .collection('goals')
        .doc('current')
        .delete();
  }

  // ==========================================================
  // History missing goals tests
  // ==========================================================

  group('History missing nutrition goals', () {
    test(
      'daily history does not use default calorie targets',
          () async {
        final loaded = await loadHistory(
          HistoryPeriod.today,
        );

        expect(loaded.targetCalories, 0);

        expect(loaded.totalCalories, 0);

        expect(loaded.meals, isEmpty);

        expect(
          loaded.period,
          HistoryPeriod.today,
        );
      },
    );

    test(
      'weekly history does not invent a weekly target',
          () async {
        final loaded = await loadHistory(
          HistoryPeriod.week,
        );

        expect(loaded.targetCalories, 0);

        expect(
          loaded.period,
          HistoryPeriod.week,
        );
      },
    );

    test(
      'monthly history does not invent a monthly target',
          () async {
        final loaded = await loadHistory(
          HistoryPeriod.month,
        );

        expect(loaded.targetCalories, 0);

        expect(
          loaded.period,
          HistoryPeriod.month,
        );
      },
    );

    test(
      'creating goals updates history without reloading',
          () async {
        final initial = await loadHistory(
          HistoryPeriod.today,
        );

        expect(initial.targetCalories, 0);

        final updatedState = historyCubit.stream
            .where(
              (state) =>
          state is HistoryLoaded &&
              state.targetCalories == 2400,
        )
            .cast<HistoryLoaded>()
            .first
            .timeout(_timeout);

        await goalsRepository.saveGoals(
          _makeGoals(calories: 2400),
        );

        final updated = await updatedState;

        expect(
          updated.targetCalories,
          2400,
        );
      },
    );

    test(
      'deleting saved goals clears history targets',
          () async {
        await goalsRepository.saveGoals(
          _makeGoals(),
        );

        final initial = await loadHistory(
          HistoryPeriod.week,
        );

        expect(
          initial.targetCalories,
          15400,
        );

        final updatedState = historyCubit.stream
            .where(
              (state) =>
          state is HistoryLoaded &&
              state.targetCalories == 0,
        )
            .cast<HistoryLoaded>()
            .first
            .timeout(_timeout);

        await deleteGoals();

        final updated = await updatedState;

        expect(updated.targetCalories, 0);
      },
    );
  });

  // ==========================================================
  // Progress missing goals tests
  // ==========================================================

  group('Progress missing nutrition goals', () {
    test(
      'missing goals disable all nutrition target flags',
          () async {
        final loaded = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          loaded.hasCalorieGoal,
          isFalse,
        );

        expect(
          loaded.hasProteinGoal,
          isFalse,
        );

        expect(
          loaded.hasWaterGoal,
          isFalse,
        );

        expect(
          loaded.proteinProgress,
          0.0,
        );

        expect(
          loaded.waterProgress,
          0.0,
        );
      },
    );

    test(
      'missing goals do not produce goal achievements',
          () async {
        final loaded = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          loaded.proteinGoalHit,
          isFalse,
        );

        expect(
          loaded.calorieGoalAchieved,
          isFalse,
        );
      },
    );

    test(
      'water intake remains visible without a target',
          () async {
        final dayId =
        MealFirestoreDataSource.dayId(
          DateTime.now(),
        );

        await mealDataSource.addWater(
          dayId,
          1000,
        );

        final loaded = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          loaded.waterLiters,
          1.0,
        );

        expect(
          loaded.hasWaterGoal,
          isFalse,
        );

        expect(
          loaded.waterProgress,
          0.0,
        );
      },
    );

    test(
      'creating goals enables progress targets immediately',
          () async {
        final initial = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          initial.hasWaterGoal,
          isFalse,
        );

        final updatedState = progressCubit.stream
            .where(
              (state) =>
          state is ProgressLoaded &&
              state.hasCalorieGoal &&
              state.hasProteinGoal &&
              state.hasWaterGoal,
        )
            .cast<ProgressLoaded>()
            .first
            .timeout(_timeout);

        await goalsRepository.saveGoals(
          _makeGoals(),
        );

        final updated = await updatedState;

        expect(
          updated.hasCalorieGoal,
          isTrue,
        );

        expect(
          updated.hasProteinGoal,
          isTrue,
        );

        expect(
          updated.hasWaterGoal,
          isTrue,
        );
      },
    );

    test(
      'deleting goals removes progress targets',
          () async {
        await goalsRepository.saveGoals(
          _makeGoals(),
        );

        final initial = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          initial.hasWaterGoal,
          isTrue,
        );

        final updatedState = progressCubit.stream
            .where(
              (state) =>
          state is ProgressLoaded &&
              !state.hasCalorieGoal &&
              !state.hasProteinGoal &&
              !state.hasWaterGoal,
        )
            .cast<ProgressLoaded>()
            .first
            .timeout(_timeout);

        await deleteGoals();

        final updated = await updatedState;

        expect(
          updated.waterProgress,
          0.0,
        );

        expect(
          updated.proteinProgress,
          0.0,
        );

        expect(
          updated.proteinGoalHit,
          isFalse,
        );

        expect(
          updated.calorieGoalAchieved,
          isFalse,
        );
      },
    );

    test(
      'invalid saved targets do not enable progress',
          () async {
        await goalsRepository.saveGoals(
          _makeGoals(
            calories: 0,
            protein: 0,
            waterMl: 0,
          ),
        );

        final loaded = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          loaded.hasCalorieGoal,
          isFalse,
        );

        expect(
          loaded.hasProteinGoal,
          isFalse,
        );

        expect(
          loaded.hasWaterGoal,
          isFalse,
        );
      },
    );

    test(
      'activity remains available without nutrition goals',
          () async {
        final loaded = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(
          loaded.periodDays,
          7,
        );

        expect(
          loaded.activeDays,
          0,
        );

        expect(
          loaded.calorieBars.length,
          7,
        );

        expect(
          loaded.barDates.length,
          7,
        );
      },
    );
  });

  // ==========================================================
  // Weight repository tests
  // ==========================================================

  group('Weight tracking integration', () {
    test(
      'new account starts without weight logs',
          () async {
        final logs =
        await weightRepository.getWeightLogs();

        expect(logs, isEmpty);
      },
    );

    test(
      'weight logs are saved and retrieved',
          () async {
        await weightRepository.addWeightLog(
          80,
          DateTime.utc(2026, 12, 1),
        );

        await weightRepository.addWeightLog(
          79.5,
          DateTime.utc(2026, 12, 2),
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(logs.length, 2);

        expect(logs.first.weightKg, 80);

        expect(logs.last.weightKg, 79.5);
      },
    );

    test(
      'weight logs are returned chronologically',
          () async {
        await weightRepository.addWeightLog(
          78,
          DateTime.utc(2026, 12, 5),
        );

        await weightRepository.addWeightLog(
          80,
          DateTime.utc(2026, 12, 1),
        );

        await weightRepository.addWeightLog(
          79,
          DateTime.utc(2026, 12, 3),
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(
          logs.map((log) => log.weightKg).toList(),
          [80.0, 79.0, 78.0],
        );
      },
    );

    test(
      'zero weight is rejected',
          () async {
        await expectLater(
          weightRepository.addWeightLog(
            0,
            DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()),
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(logs, isEmpty);
      },
    );

    test(
      'negative weight is rejected',
          () async {
        await expectLater(
          weightRepository.addWeightLog(
            -10,
            DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()),
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(logs, isEmpty);
      },
    );

    test(
      'non-finite weight values are rejected',
          () async {
        await expectLater(
          weightRepository.addWeightLog(
            double.nan,
            DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()),
        );

        await expectLater(
          weightRepository.addWeightLog(
            double.infinity,
            DateTime.now(),
          ),
          throwsA(isA<ArgumentError>()),
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(logs, isEmpty);
      },
    );

    test(
      'weight can be recorded without nutrition goals',
          () async {
        final initial = await loadProgress(
          ProgressPeriod.weekly,
        );

        expect(initial.weightPoints, isEmpty);

        expect(
          initial.hasCalorieGoal,
          isFalse,
        );

        await progressCubit.addWeight(78.5);

        final loaded =
        progressCubit.state as ProgressLoaded;

        expect(
          loaded.weightPoints,
          [78.5],
        );

        expect(
          loaded.hasCalorieGoal,
          isFalse,
        );

        final logs =
        await weightRepository.getWeightLogs();

        expect(logs.length, 1);

        expect(logs.single.weightKg, 78.5);
      },
    );

    test(
      'different accounts have separate weight logs',
          () async {
        await weightRepository.addWeightLog(
          80,
          DateTime.now(),
        );

        final otherAuth = MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(
            uid: 'another_tracking_user',
            email: 'another@example.com',
          ),
        );

        final otherRepository =
        WeightRepositoryImpl(
          remoteDataSource: WeightRemoteDataSource(
            firestore: firestore,
            auth: otherAuth,
          ),
        );

        final initialOtherLogs =
        await otherRepository.getWeightLogs();

        expect(
          initialOtherLogs,
          isEmpty,
        );

        await otherRepository.addWeightLog(
          65,
          DateTime.now(),
        );

        final firstUserLogs =
        await weightRepository.getWeightLogs();

        final secondUserLogs =
        await otherRepository.getWeightLogs();

        expect(firstUserLogs.length, 1);

        expect(secondUserLogs.length, 1);

        expect(
          firstUserLogs.single.weightKg,
          80,
        );

        expect(
          secondUserLogs.single.weightKg,
          65,
        );
      },
    );

    test(
      'signed-out users cannot read weight logs',
          () async {
        await auth.signOut();

        await expectLater(
          weightRepository.getWeightLogs(),
          throwsA(isA<StateError>()),
        );
      },
    );

    test(
      'signed-out users cannot save weight logs',
          () async {
        await auth.signOut();

        await expectLater(
          weightRepository.addWeightLog(
            80,
            DateTime.now(),
          ),
          throwsA(isA<StateError>()),
        );
      },
    );
  });
}
