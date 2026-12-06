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

  ProgressPeriod _period = ProgressPeriod.weekly;
  List<MealEntity> _meals = const [];
  UserGoalsEntity? _goals;
  List<double> _weightPoints = const [];
  int _waterMl = 0;
  bool _hasMeals = false;

  ProgressCubit({
    required this.mealRepository,
    required this.goalsRepository,
    required this.mealDataSource,
    required this.weightRepository,
  }) : super(const ProgressInitial());

  Future<void> load(ProgressPeriod period) async {
    if (isClosed) return;

    _period = period;
    _hasMeals = false;

    emit(const ProgressLoading());

    await _mealsSubscription?.cancel();
    await _waterSubscription?.cancel();

    try {
      _goals = await goalsRepository.getGoals();
    } catch (_) {
      _goals = null;
    }

    try {
      final logs = await weightRepository.getWeightLogs();
      _weightPoints = logs.map((log) => log.weightKg).toList();
    } catch (_) {
      _weightPoints = const [];
    }

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    final periodDays = switch (period) {
      ProgressPeriod.weekly => 7,
      ProgressPeriod.monthly => 28,
      ProgressPeriod.threeMonths => 90,
    };

    final rangeStart = todayStart.subtract(Duration(days: periodDays - 1));
    final rangeEnd = todayStart.add(const Duration(days: 1));

    final dayId =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    _waterSubscription = mealDataSource.watchWater(dayId).listen((waterMl) {
      _waterMl = waterMl;

      if (_hasMeals) {
        _emitLoaded();
      }
    }, onError: (_) {});

    _mealsSubscription = mealRepository
        .watchMealsByDateRange(rangeStart.toUtc(), rangeEnd.toUtc())
        .listen(
          (meals) {
            _meals = meals;
            _hasMeals = true;
            _emitLoaded();
          },
          onError: (Object error) {
            if (isClosed) return;

            emit(ProgressError(error.toString()));
          },
        );
  }

  Future<void> addWeight(double weightKg) async {
    if (isClosed) return;

    try {
      await weightRepository.addWeightLog(weightKg, DateTime.now());
      final logs = await weightRepository.getWeightLogs();
      _weightPoints = logs.map((log) => log.weightKg).toList();
      _emitLoaded();
    } catch (error) {
      if (isClosed) return;

      emit(ProgressError(error.toString()));
    }
  }

  void _emitLoaded() {
    if (isClosed) return;

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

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

      final day = DateTime(loggedAt.year, loggedAt.month, loggedAt.day);

      dailyCalories[day] = (dailyCalories[day] ?? 0) + meal.exactTotalCalories;
      dailyProtein[day] = (dailyProtein[day] ?? 0) + meal.exactTotalProtein;
    }

    final calorieBars = <double>[];
    final barDates = <DateTime>[];

    if (_period == ProgressPeriod.weekly) {
      for (var i = 6; i >= 0; i--) {
        final day = todayStart.subtract(Duration(days: i));
        barDates.add(day);
        calorieBars.add(dailyCalories[day] ?? 0);
      }
    } else if (_period == ProgressPeriod.monthly) {
      for (var week = 3; week >= 0; week--) {
        final weekStart = todayStart.subtract(Duration(days: week * 7 + 6));
        var weekTotal = 0.0;

        for (var i = 0; i < 7; i++) {
          final day = weekStart.add(Duration(days: i));
          weekTotal += dailyCalories[day] ?? 0;
        }

        barDates.add(weekStart);
        calorieBars.add(weekTotal / 7);
      }
    } else {
      for (var month = 2; month >= 0; month--) {
        final monthStart = DateTime(now.year, now.month - month, 1);
        final nextMonth = DateTime(now.year, now.month - month + 1, 1);
        final daysInMonth = nextMonth.difference(monthStart).inDays;
        var monthTotal = 0.0;

        for (var i = 0; i < daysInMonth; i++) {
          final day = monthStart.add(Duration(days: i));
          monthTotal += dailyCalories[day] ?? 0;
        }

        barDates.add(monthStart);
        calorieBars.add(monthTotal / daysInMonth);
      }
    }

    final totalCalories = dailyCalories.values.fold<double>(
      0,
      (sum, value) => sum + value,
    );

    final totalProtein = dailyProtein.values.fold<double>(
      0,
      (sum, value) => sum + value,
    );

    final averageCalories = (totalCalories / periodDays).round();
    final averageProtein = (totalProtein / periodDays).round();

    final proteinGoal = _goals?.dailyProteinGrams ?? 140;
    final waterGoalMl = _goals?.dailyWaterMl ?? 2500;
    final calorieGoal = _goals?.dailyCalories ?? 2200;

    final todayCalories = dailyCalories[todayStart] ?? 0;
    final todayProtein = dailyProtein[todayStart] ?? 0;

    var streak = true;

    for (var i = 0; i < 7; i++) {
      final day = todayStart.subtract(Duration(days: i));

      if ((dailyCalories[day] ?? 0) <= 0) {
        streak = false;
        break;
      }
    }

    emit(
      ProgressLoaded(
        period: _period,
        calorieBars: calorieBars,
        barDates: barDates,
        highlightIndex: calorieBars.length - 1,
        averageCalories: averageCalories,
        averageProtein: averageProtein,
        proteinProgress: proteinGoal > 0
            ? (averageProtein / proteinGoal).clamp(0.0, 1.0).toDouble()
            : 0,
        waterLiters: _waterMl / 1000,
        waterProgress: waterGoalMl > 0
            ? (_waterMl / waterGoalMl).clamp(0.0, 1.0).toDouble()
            : 0,
        activeDays: dailyCalories.keys
            .where((day) => (dailyCalories[day] ?? 0) > 0)
            .length,
        periodDays: periodDays,
        sevenDayStreak: streak,
        proteinGoalHit: todayProtein >= proteinGoal,
        healthyMealsAchievement: _meals.length >= 25,
        calorieGoalAchieved: todayCalories > 0 && todayCalories <= calorieGoal,
        weightPoints: _weightPoints,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _mealsSubscription?.cancel();
    await _waterSubscription?.cancel();
    return super.close();
  }
}
