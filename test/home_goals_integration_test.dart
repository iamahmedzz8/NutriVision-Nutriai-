
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

// ============================================================
// Fake meals source
// ============================================================

class _FakeMealsSource implements HomeMealsSource {
  final controller =
  StreamController<List<MealEntity>>.broadcast();

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      ) {
    return controller.stream;
  }

  Future<void> dispose() async {
    await controller.close();
  }
}

// ============================================================
// Fake water source
// ============================================================

class _FakeWaterSource implements HomeWaterSource {
  final controller =
  StreamController<int>.broadcast();

  int waterMl = 0;
  int addCalls = 0;

  @override
  Stream<int> watchWater(String dayId) {
    return controller.stream;
  }

  @override
  Future<int> addWater(
      String dayId,
      int deltaMl,
      ) async {
    addCalls++;

    waterMl += deltaMl;

    controller.add(waterMl);

    return waterMl;
  }

  void setWater(int value) {
    waterMl = value;

    controller.add(value);
  }

  Future<void> dispose() async {
    await controller.close();
  }
}

// ============================================================
// Fake goals repository
// ============================================================

class _FakeGoalsRepository
    implements GoalsRepository {
  final controller =
  StreamController<UserGoalsEntity?>.broadcast();

  UserGoalsEntity? currentGoals;

  bool throwOnWatch = false;

  int watchCalls = 0;

  @override
  Future<UserGoalsEntity?> getGoals() async {
    return currentGoals;
  }

  @override
  Future<void> saveGoals(
      UserGoalsEntity goals,
      ) async {
    currentGoals = goals;

    controller.add(goals);
  }

  @override
  Stream<UserGoalsEntity?> watchGoals() {
    watchCalls++;

    if (throwOnWatch) {
      throw StateError('Goals unavailable.');
    }

    return controller.stream;
  }

  @override
  Future<bool> createGoalsIfMissing(
      UserGoalsEntity goals,
      ) async {
    if (currentGoals != null) {
      return false;
    }

    await saveGoals(goals);

    return true;
  }

  void setGoals(UserGoalsEntity? goals) {
    currentGoals = goals;

    controller.add(goals);
  }

  void emitError() {
    controller.addError(
      StateError('Failed to load goals.'),
    );
  }

  Future<void> dispose() async {
    await controller.close();
  }
}

// ============================================================
// Test goals
// ============================================================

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

Future<void> _flushEvents() async {
  await Future<void>.delayed(Duration.zero);
}

// ============================================================
// Tests
// ============================================================

void main() {
  late _FakeMealsSource mealsSource;
  late _FakeWaterSource waterSource;
  late _FakeGoalsRepository goalsRepository;

  late StreamController<String?> sessions;

  late HomeCubit cubit;

  setUp(() {
    mealsSource = _FakeMealsSource();
    waterSource = _FakeWaterSource();
    goalsRepository = _FakeGoalsRepository();

    sessions =
    StreamController<String?>.broadcast();

    cubit = HomeCubit(
      mealsSource: mealsSource,
      waterSource: waterSource,
      goalsRepository: goalsRepository,
      sessionChanges: sessions.stream,
      now: () => DateTime(2026, 12, 6, 12),
    );
  });

  tearDown(() async {
    await cubit.close();

    await sessions.close();

    await mealsSource.dispose();
    await waterSource.dispose();
    await goalsRepository.dispose();
  });

  Future<void> startDashboard({
    String uid = 'test-user',
  }) async {
    cubit.start();

    sessions.add(uid);

    await _flushEvents();
  }

  Future<void> emitEmptyMeals() async {
    mealsSource.controller.add(const []);

    await _flushEvents();
  }

  group('Home goals integration', () {
    // ========================================================
    // 1. Goals loading
    // ========================================================

    test(
      'goals remain loading while meals are available',
          () async {
        await startDashboard();

        await emitEmptyMeals();

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.loading,
        );

        expect(cubit.state.goals, isNull);

        expect(cubit.state.hasGoals, isFalse);

        expect(cubit.state.goalsLoading, isTrue);
      },
    );

    // ========================================================
    // 2. Missing goals
    // ========================================================

    test(
      'missing goals are unavailable without defaults',
          () async {
        await startDashboard();

        goalsRepository.setGoals(null);

        await emitEmptyMeals();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.unavailable,
        );

        expect(cubit.state.goals, isNull);

        expect(cubit.state.hasGoals, isFalse);

        expect(cubit.state.goalsFailed, isFalse);

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );
      },
    );

    // ========================================================
    // 3. Saved goals
    // ========================================================

    test(
      'saved nutrition goals are available',
          () async {
        await startDashboard();

        final goals = _makeGoals();

        goalsRepository.setGoals(goals);

        await emitEmptyMeals();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.available,
        );

        expect(cubit.state.hasGoals, isTrue);

        expect(
          cubit.state.goals?.dailyCalories,
          2200,
        );

        expect(
          cubit.state.goals?.dailyProteinGrams,
          140,
        );

        expect(
          cubit.state.goals?.dailyWaterMl,
          2500,
        );
      },
    );

    // ========================================================
    // 4. Live goal updates
    // ========================================================

    test(
      'updated goals are reflected immediately',
          () async {
        await startDashboard();

        goalsRepository.setGoals(
          _makeGoals(),
        );

        await emitEmptyMeals();

        goalsRepository.setGoals(
          _makeGoals(
            calories: 2500,
            protein: 160,
            waterMl: 3000,
          ),
        );

        await _flushEvents();

        expect(
          cubit.state.goals?.dailyCalories,
          2500,
        );

        expect(
          cubit.state.goals?.dailyProteinGrams,
          160,
        );

        expect(
          cubit.state.goals?.dailyWaterMl,
          3000,
        );

        expect(cubit.state.hasGoals, isTrue);
      },
    );

    // ========================================================
    // 5. Goals stream error
    // ========================================================

    test(
      'goal errors do not block meal data',
          () async {
        await startDashboard();

        goalsRepository.setGoals(
          _makeGoals(),
        );

        await emitEmptyMeals();

        goalsRepository.emitError();

        await _flushEvents();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.error,
        );

        expect(cubit.state.goals, isNull);

        expect(cubit.state.goalsFailed, isTrue);

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );
      },
    );

    // ========================================================
    // 6. Meal updates preserve goal errors
    // ========================================================

    test(
      'meal updates do not clear goal errors',
          () async {
        await startDashboard();

        goalsRepository.emitError();

        await _flushEvents();

        await emitEmptyMeals();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.error,
        );

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );

        expect(cubit.state.goalsFailed, isTrue);
      },
    );

    // ========================================================
    // 7. Recovery after goal errors
    // ========================================================

    test(
      'successful goal update recovers from an error',
          () async {
        await startDashboard();

        await emitEmptyMeals();

        goalsRepository.emitError();

        await _flushEvents();

        expect(cubit.state.goalsFailed, isTrue);

        goalsRepository.setGoals(
          _makeGoals(calories: 2400),
        );

        await _flushEvents();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.available,
        );

        expect(cubit.state.goalsFailed, isFalse);

        expect(
          cubit.state.goals?.dailyCalories,
          2400,
        );
      },
    );

    // ========================================================
    // 8. Synchronous goal loading error
    // ========================================================

    test(
      'synchronous goal failure does not block home',
          () async {
        goalsRepository.throwOnWatch = true;

        await startDashboard();

        await emitEmptyMeals();

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.error,
        );

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );

        expect(cubit.state.goals, isNull);
      },
    );

    // ========================================================
    // 9. Water without nutrition goals
    // ========================================================

    test(
      'water can be recorded without saved goals',
          () async {
        await startDashboard();

        goalsRepository.setGoals(null);

        await emitEmptyMeals();

        waterSource.setWater(1000);

        await _flushEvents();

        await cubit.addWater(250);

        await _flushEvents();

        expect(cubit.state.waterMl, 1250);

        expect(waterSource.addCalls, 1);

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.unavailable,
        );
      },
    );

    // ========================================================
    // 10. Water after reaching saved target
    // ========================================================

    test(
      'water logging continues beyond saved target',
          () async {
        await startDashboard();

        goalsRepository.setGoals(
          _makeGoals(waterMl: 2500),
        );

        await emitEmptyMeals();

        waterSource.setWater(2500);

        await _flushEvents();

        await cubit.addWater(250);

        await _flushEvents();

        expect(cubit.state.waterMl, 2750);

        expect(waterSource.addCalls, 1);

        expect(
          cubit.state.goals?.dailyWaterMl,
          2500,
        );
      },
    );

    // ========================================================
    // 11. Water after a goals error
    // ========================================================

    test(
      'water updates preserve goal errors',
          () async {
        await startDashboard();

        await emitEmptyMeals();

        goalsRepository.emitError();

        await _flushEvents();

        await cubit.addWater(250);

        await _flushEvents();

        expect(cubit.state.waterMl, 250);

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.error,
        );

        expect(cubit.state.goalsFailed, isTrue);
      },
    );

    // ========================================================
    // 12. Deleted goals
    // ========================================================

    test(
      'deleted goals clear previously saved targets',
          () async {
        await startDashboard();

        goalsRepository.setGoals(
          _makeGoals(),
        );

        await emitEmptyMeals();

        expect(cubit.state.hasGoals, isTrue);

        goalsRepository.setGoals(null);

        await _flushEvents();

        expect(cubit.state.goals, isNull);

        expect(cubit.state.hasGoals, isFalse);

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.unavailable,
        );
      },
    );

    // ========================================================
    // 13. Logout clears previous account data
    // ========================================================

    test(
      'logout clears goals and water data',
          () async {
        await startDashboard();

        goalsRepository.setGoals(
          _makeGoals(),
        );

        waterSource.setWater(1500);

        await emitEmptyMeals();

        sessions.add(null);

        await _flushEvents();

        expect(cubit.state.goals, isNull);

        expect(cubit.state.waterMl, 0);

        expect(cubit.state.meals, isEmpty);

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.unavailable,
        );

        expect(
          cubit.state.status,
          HomeStatus.empty,
        );

        await cubit.addWater(250);

        expect(waterSource.addCalls, 0);
      },
    );

    // ========================================================
    // 14. Account switching
    // ========================================================

    test(
      'switching accounts clears previous nutrition goals',
          () async {
        await startDashboard(
          uid: 'user-a',
        );

        goalsRepository.setGoals(
          _makeGoals(calories: 2200),
        );

        await emitEmptyMeals();

        expect(
          cubit.state.goals?.dailyCalories,
          2200,
        );

        sessions.add('user-b');

        await _flushEvents();

        expect(cubit.state.goals, isNull);

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.loading,
        );

        goalsRepository.setGoals(
          _makeGoals(calories: 2800),
        );

        await emitEmptyMeals();

        expect(
          cubit.state.goals?.dailyCalories,
          2800,
        );

        expect(
          cubit.state.goalsStatus,
          HomeGoalsStatus.available,
        );

        expect(
          goalsRepository.watchCalls,
          2,
        );
      },
    );
  });
}
