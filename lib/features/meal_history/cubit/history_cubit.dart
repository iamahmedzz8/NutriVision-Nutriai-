import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';
import 'package:nutrivision/features/meal_history/cubit/history_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';

enum HistoryPeriod { today, week, month }

class HistoryCubit extends Cubit<HistoryState> {
  final MealRepository mealRepository;
  final GoalsRepository goalsRepository;

  StreamSubscription<List<MealEntity>>? _subscription;

  HistoryCubit({
    required this.mealRepository,
    required this.goalsRepository,
  }) : super(const HistoryInitial());

  Future<void> load(HistoryPeriod period) async {
    if (isClosed) return;

    emit(const HistoryLoading());

    await _subscription?.cancel();

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    final rangeStart = switch (period) {
      HistoryPeriod.today => todayStart,
      HistoryPeriod.week => todayStart.subtract(const Duration(days: 6)),
      HistoryPeriod.month => DateTime(now.year, now.month, 1),
    };

    final rangeEnd = todayStart.add(const Duration(days: 1));

    final goals = await goalsRepository.getGoals();
    final dailyTarget = goals?.dailyCalories ?? 2200;

    final periodDays = switch (period) {
      HistoryPeriod.today => 1,
      HistoryPeriod.week => 7,
      HistoryPeriod.month => now.day,
    };

    _subscription = mealRepository
        .watchMealsByDateRange(rangeStart.toUtc(), rangeEnd.toUtc())
        .listen(
          (meals) {
            if (isClosed) return;

            final sortedMeals = [...meals]
              ..sort((a, b) {
                final aTime =
                    a.loggedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
                final bTime =
                    b.loggedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
                return bTime.compareTo(aTime);
              });

            final totalCalories = sortedMeals
                .fold<double>(
                  0,
                  (sum, meal) => sum + meal.exactTotalCalories,
                )
                .round();

            emit(
              HistoryLoaded(
                period: period,
                meals: sortedMeals,
                totalCalories: totalCalories,
                targetCalories: dailyTarget * periodDays,
              ),
            );
          },
          onError: (Object error) {
            if (isClosed) return;

            emit(HistoryError(error.toString()));
          },
        );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}