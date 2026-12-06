
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/progress/cubit/progress_state.dart';
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

enum ProgressPeriod { weekly, monthly, threeMonths }

class ProgressCubit extends Cubit<ProgressState> {
  final MealRepository mealRepository;
  final GoalsRepository goalsRepository;
  final MealFirestoreDataSource mealDataSource;
  final WeightRepository weightRepository;

  StreamSubscription<List<MealEntity>>? _mealsSubscription;
  StreamSubscription<int>? _waterSubscription;
  StreamSubscription<UserGoalsEntity?>? _goalsSubscription;

  ProgressPeriod _period = ProgressPeriod.weekly;

  List<MealEntity> _meals = const [];
  UserGoalsEntity? _goals;
  List<double> _weightPoints = const [];

  int _waterMl = 0;
  int _requestId = 0;

  String? _activeUid;

  bool _hasMeals = false;
  bool _hasGoals = false;
  bool _hasWater = false;

  bool _mealsFailed = false;
  bool _goalsFailed = false;
  bool _waterFailed = false;

  bool _isClosing = false;
  bool _isAddingWeight = false;

  ProgressCubit({
    required this.mealRepository,
    required this.goalsRepository,
    required this.mealDataSource,
    required this.weightRepository,
  }) : super(const ProgressInitial());

  bool _isActive(int requestId) {
    return !isClosed &&
        !_isClosing &&
        requestId == _requestId;
  }

  void _ensureSession(String uid) {
    mealDataSource.ensureSession(uid);

    final goalsRepo = goalsRepository;

    if (goalsRepo is GoalsSessionGuard) {
      (goalsRepo as GoalsSessionGuard)
          .ensureSession(uid);
    }

    final weightRepo = weightRepository;

    if (weightRepo is WeightSessionGuard) {
      (weightRepo as WeightSessionGuard)
          .ensureSession(uid);
    }

    final mealsRepo = mealRepository;

    if (mealsRepo is MealSessionGuard) {
      final guard = mealsRepo as MealSessionGuard;

      final mealSession = guard.captureSession();

      if (mealSession != null) {
        guard.ensureSession(uid);
      }
    }
  }

  // ==============================
  // Cancel subscriptions
  // ==============================

  Future<void> _cancelSubscriptions() async {
    final meals = _mealsSubscription;
    final water = _waterSubscription;
    final goals = _goalsSubscription;

    _mealsSubscription = null;
    _waterSubscription = null;
    _goalsSubscription = null;

    await Future.wait<void>([
      if (meals != null) meals.cancel(),
      if (water != null) water.cancel(),
      if (goals != null) goals.cancel(),
    ]);
  }

  // ==============================
  // Load progress
  // ==============================

  Future<void> load(ProgressPeriod period) async {
    if (isClosed || _isClosing) return;

    final requestId = ++_requestId;

    _period = period;
    _activeUid = null;

    _hasMeals = false;
    _hasGoals = false;
    _hasWater = false;

    _mealsFailed = false;
    _goalsFailed = false;
    _waterFailed = false;

    _meals = const [];
    _goals = null;
    _weightPoints = const [];
    _waterMl = 0;

    emit(const ProgressLoading());

    try {
      await _cancelSubscriptions();

      if (!_isActive(requestId)) return;

      final uid = mealDataSource.currentUid;

      _ensureSession(uid);

      _activeUid = uid;

      // Load weight logs.
      final logs =
      await weightRepository.getWeightLogs();

      if (!_isActive(requestId)) return;

      _ensureSession(uid);

      _weightPoints = logs
          .map((log) => log.weightKg)
          .toList();

      final now = DateTime.now();

      final periodDays = switch (period) {
        ProgressPeriod.weekly => 7,
        ProgressPeriod.monthly => 28,
        ProgressPeriod.threeMonths => 90,
      };

      final rangeStart = DateTime(
        now.year,
        now.month,
        now.day - periodDays + 1,
      );

      final rangeEnd = DateTime(
        now.year,
        now.month,
        now.day + 1,
      );

      final dayId =
      MealFirestoreDataSource.dayId(now);

      // ==============================
      // Live nutrition goals
      // ==============================

      _goalsSubscription = goalsRepository
          .watchGoals()
          .listen(
            (goals) {
          if (!_isActive(requestId)) return;

          try {
            _ensureSession(uid);

            _goals = goals;
            _hasGoals = true;
            _goalsFailed = false;

            _emitLoaded();
          } catch (_) {
            if (!_isActive(requestId)) return;

            _goalsFailed = true;

            emit(
              const ProgressError(
                'Unable to load nutrition goals.',
              ),
            );
          }
        },
        onError: (Object error) {
          if (!_isActive(requestId)) return;

          _goalsFailed = true;

          emit(
            const ProgressError(
              'Unable to load nutrition goals.',
            ),
          );
        },
      );

      // ==============================
      // Live hydration
      // ==============================

      _waterSubscription = mealDataSource
          .watchWater(dayId)
          .listen(
            (waterMl) {
          if (!_isActive(requestId)) return;

          try {
            _ensureSession(uid);

            _waterMl = waterMl;
            _hasWater = true;
            _waterFailed = false;

            _emitLoaded();
          } catch (_) {
            if (!_isActive(requestId)) return;

            _waterFailed = true;

            emit(
              const ProgressError(
                'Unable to load hydration data.',
              ),
            );
          }
        },
        onError: (Object error) {
          if (!_isActive(requestId)) return;

          _waterFailed = true;

          emit(
            const ProgressError(
              'Unable to load hydration data.',
            ),
          );
        },
      );

      // ==============================
      // Live meals
      // ==============================

      _mealsSubscription = mealRepository
          .watchMealsByDateRange(
        rangeStart.toUtc(),
        rangeEnd.toUtc(),
      )
          .listen(
            (meals) {
          if (!_isActive(requestId)) return;

          try {
            _ensureSession(uid);

            _meals = meals
                .where(
                  (meal) => meal.loggedAt != null,
            )
                .toList();

            _hasMeals = true;
            _mealsFailed = false;

            _emitLoaded();
          } catch (_) {
            if (!_isActive(requestId)) return;

            _mealsFailed = true;

            emit(
              const ProgressError(
                'Unable to load progress data.',
              ),
            );
          }
        },
        onError: (Object error) {
          if (!_isActive(requestId)) return;

          _mealsFailed = true;

          emit(
            const ProgressError(
              'Unable to load meal data.',
            ),
          );
        },
      );
    } catch (_) {
      if (!_isActive(requestId)) return;

      final failedRequest = ++_requestId;

      _activeUid = null;

      try {
        await _cancelSubscriptions();
      } catch (_) {
        // Failed subscriptions have been invalidated.
      }

      if (_isActive(failedRequest)) {
        emit(
          const ProgressError(
            'Unable to load progress data.',
          ),
        );
      }
    }
  }

  // ==============================
  // Add weight
  // ==============================

  Future<void> addWeight(double weightKg) async {
    if (isClosed ||
        _isClosing ||
        _isAddingWeight ||
        state is! ProgressLoaded) {
      return;
    }

    if (!weightKg.isFinite || weightKg <= 0) {
      return;
    }

    final uid = _activeUid;

    if (uid == null) return;

    final requestId = _requestId;

    _isAddingWeight = true;

    try {
      _ensureSession(uid);

      await weightRepository.addWeightLog(
        weightKg,
        DateTime.now(),
      );

      if (!_isActive(requestId)) return;

      _ensureSession(uid);

      final logs =
      await weightRepository.getWeightLogs();

      if (!_isActive(requestId)) return;

      _ensureSession(uid);

      _weightPoints = logs
          .map((log) => log.weightKg)
          .toList();

      _emitLoaded();
    } catch (_) {
      if (!_isActive(requestId)) return;

      emit(
        const ProgressError(
          'Unable to save weight.',
        ),
      );
    } finally {
      _isAddingWeight = false;
    }
  }

  // ==============================
  // Calculate progress
  // ==============================

  void _emitLoaded() {
    if (isClosed ||
        _isClosing ||
        !_hasMeals ||
        !_hasGoals ||
        !_hasWater ||
        _mealsFailed ||
        _goalsFailed ||
        _waterFailed) {
      return;
    }

    final uid = _activeUid;

    if (uid == null) return;

    _ensureSession(uid);

    final now = DateTime.now();

    final todayStart = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final periodDays = switch (_period) {
      ProgressPeriod.weekly => 7,
      ProgressPeriod.monthly => 28,
      ProgressPeriod.threeMonths => 90,
    };

    final dailyCalories = <DateTime, double>{};
    final dailyProtein = <DateTime, double>{};

    for (final meal in _meals) {
      final loggedAt = meal.loggedAt?.toLocal();

      if (loggedAt == null) continue;

      final day = DateTime(
        loggedAt.year,
        loggedAt.month,
        loggedAt.day,
      );

      dailyCalories[day] =
          (dailyCalories[day] ?? 0) +
              meal.exactTotalCalories;

      dailyProtein[day] =
          (dailyProtein[day] ?? 0) +
              meal.exactTotalProtein;
    }

    final calorieBars = <double>[];
    final barDates = <DateTime>[];

    // Weekly chart.
    if (_period == ProgressPeriod.weekly) {
      for (var i = 6; i >= 0; i--) {
        final day = todayStart.subtract(
          Duration(days: i),
        );

        barDates.add(day);

        calorieBars.add(
          dailyCalories[day] ?? 0,
        );
      }
    }

    // Monthly chart.
    else if (_period == ProgressPeriod.monthly) {
      for (var week = 3; week >= 0; week--) {
        final weekStart = todayStart.subtract(
          Duration(days: week * 7 + 6),
        );

        var weekTotal = 0.0;

        for (var i = 0; i < 7; i++) {
          final day = weekStart.add(
            Duration(days: i),
          );

          weekTotal += dailyCalories[day] ?? 0;
        }

        barDates.add(weekStart);
        calorieBars.add(weekTotal / 7);
      }
    }

    // Three-month chart.
    else {
      for (var month = 2; month >= 0; month--) {
        final monthStart = DateTime(
          now.year,
          now.month - month,
          1,
        );

        final nextMonth = DateTime(
          now.year,
          now.month - month + 1,
          1,
        );

        final daysInMonth =
            nextMonth.difference(monthStart).inDays;

        var monthTotal = 0.0;

        for (var i = 0; i < daysInMonth; i++) {
          final day = monthStart.add(
            Duration(days: i),
          );

          monthTotal += dailyCalories[day] ?? 0;
        }

        barDates.add(monthStart);

        calorieBars.add(
          monthTotal / daysInMonth,
        );
      }
    }

    final totalCalories = dailyCalories.values
        .fold<double>(
      0,
          (sum, value) => sum + value,
    );

    final totalProtein = dailyProtein.values
        .fold<double>(
      0,
          (sum, value) => sum + value,
    );

    final averageCalories =
    (totalCalories / periodDays).round();

    final averageProtein =
    (totalProtein / periodDays).round();

    // ==============================
    // Saved goals only
    // ==============================

    final proteinGoal =
        _goals?.dailyProteinGrams ?? 0;

    final waterGoalMl =
        _goals?.dailyWaterMl ?? 0;

    final calorieGoal =
        _goals?.dailyCalories ?? 0;

    final hasProteinGoal = proteinGoal > 0;
    final hasWaterGoal = waterGoalMl > 0;
    final hasCalorieGoal = calorieGoal > 0;

    final todayCalories =
        dailyCalories[todayStart] ?? 0;

    final todayProtein =
        dailyProtein[todayStart] ?? 0;

    // ==============================
    // Achievements
    // ==============================

    var streak = true;

    for (var i = 0; i < 7; i++) {
      final day = todayStart.subtract(
        Duration(days: i),
      );

      if ((dailyCalories[day] ?? 0) <= 0) {
        streak = false;
        break;
      }
    }

    emit(
      ProgressLoaded(
        period: _period,

        calorieBars:
        List.unmodifiable(calorieBars),

        barDates:
        List.unmodifiable(barDates),

        highlightIndex: calorieBars.length - 1,

        averageCalories: averageCalories,
        averageProtein: averageProtein,

        proteinProgress: hasProteinGoal
            ? (averageProtein / proteinGoal)
            .clamp(0.0, 1.0)
            .toDouble()
            : 0.0,

        waterLiters: _waterMl / 1000,

        waterProgress: hasWaterGoal
            ? (_waterMl / waterGoalMl)
            .clamp(0.0, 1.0)
            .toDouble()
            : 0.0,

        activeDays: dailyCalories.keys
            .where(
              (day) =>
          (dailyCalories[day] ?? 0) > 0,
        )
            .length,

        periodDays: periodDays,

        sevenDayStreak: streak,

        proteinGoalHit:
        hasProteinGoal &&
            todayProtein >= proteinGoal,

        healthyMealsAchievement:
        _meals.length >= 25,

        calorieGoalAchieved:
        hasCalorieGoal &&
            todayCalories > 0 &&
            todayCalories <= calorieGoal,

        weightPoints:
        List.unmodifiable(_weightPoints),

        hasCalorieGoal: hasCalorieGoal,
        hasProteinGoal: hasProteinGoal,
        hasWaterGoal: hasWaterGoal,
      ),
    );
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _requestId++;

    _activeUid = null;

    try {
      await _cancelSubscriptions();
    } finally {
      await super.close();
    }
  }
}
