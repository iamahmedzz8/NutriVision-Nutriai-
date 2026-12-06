
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';
import 'package:nutrivision/features/meal_history/cubit/history_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';

enum HistoryPeriod { today, week, month }

class HistoryCubit extends Cubit<HistoryState> {
  final MealRepository mealRepository;
  final GoalsRepository goalsRepository;

  StreamSubscription<List<MealEntity>>? _subscription;
  StreamSubscription<UserGoalsEntity?>? _goalsSubscription;

  int _requestId = 0;
  bool _isClosing = false;

  HistoryCubit({
    required this.mealRepository,
    required this.goalsRepository,
  }) : super(const HistoryInitial());

  bool _isActive(int requestId) {
    return !isClosed &&
        !_isClosing &&
        requestId == _requestId;
  }

  Future<void> _cancelSubscriptions() async {
    final meals = _subscription;
    final goals = _goalsSubscription;

    _subscription = null;
    _goalsSubscription = null;

    await Future.wait<void>([
      if (meals != null) meals.cancel(),
      if (goals != null) goals.cancel(),
    ]);
  }

  Future<void> load(HistoryPeriod period) async {
    if (isClosed || _isClosing) return;

    final requestId = ++_requestId;

    emit(const HistoryLoading());

    try {
      await _cancelSubscriptions();

      if (!_isActive(requestId)) return;

      final repository = mealRepository;

      final guard = repository is MealSessionGuard
          ? repository as MealSessionGuard
          : null;

      final session = guard?.captureSession();

      final goalsRepo = goalsRepository;

      final goalsGuard = goalsRepo is GoalsSessionGuard
          ? goalsRepo as GoalsSessionGuard
          : null;

      final goalsSession =
      goalsGuard?.captureSession();

      if (session != null &&
          goalsSession != null &&
          session != goalsSession) {
        throw StateError(
          'Repository session mismatch.',
        );
      }

      void checkSession() {
        guard?.ensureSession(session);

        if (goalsGuard != null &&
            goalsSession != null) {
          goalsGuard.ensureSession(goalsSession);
        }
      }

      checkSession();

      final now = DateTime.now();

      final todayStart = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final rangeStart = switch (period) {
        HistoryPeriod.today => todayStart,
        HistoryPeriod.week => DateTime(
          now.year,
          now.month,
          now.day - 6,
        ),
        HistoryPeriod.month => DateTime(
          now.year,
          now.month,
          1,
        ),
      };

      final rangeEnd = DateTime(
        now.year,
        now.month,
        now.day + 1,
      );

      final periodDays = switch (period) {
        HistoryPeriod.today => 1,
        HistoryPeriod.week => 7,
        HistoryPeriod.month => now.day,
      };

      List<MealEntity> currentMeals = const [];
      UserGoalsEntity? currentGoals;

      bool hasMeals = false;
      bool hasGoals = false;

      bool mealsFailed = false;
      bool goalsFailed = false;

      void emitLoaded() {
        if (!_isActive(requestId) ||
            !hasMeals ||
            !hasGoals ||
            mealsFailed ||
            goalsFailed) {
          return;
        }

        checkSession();

        final sortedMeals = currentMeals
            .where((meal) => meal.loggedAt != null)
            .toList()
          ..sort(
                (a, b) =>
                b.loggedAt!.compareTo(a.loggedAt!),
          );

        final totalCalories = sortedMeals
            .fold<double>(
          0,
              (sum, meal) =>
          sum + meal.exactTotalCalories,
        )
            .round();

        final savedTarget =
            currentGoals?.dailyCalories;

        // Zero represents an unavailable calorie goal.
        final dailyTarget =
        savedTarget != null && savedTarget > 0
            ? savedTarget
            : 0;

        emit(
          HistoryLoaded(
            period: period,
            meals: List.unmodifiable(sortedMeals),
            totalCalories: totalCalories,
            targetCalories: dailyTarget * periodDays,
          ),
        );
      }

      // ==============================
      // Live nutrition goals
      // ==============================

      _goalsSubscription = goalsRepository
          .watchGoals()
          .listen(
            (goals) {
          if (!_isActive(requestId)) return;

          try {
            checkSession();

            currentGoals = goals;
            hasGoals = true;
            goalsFailed = false;

            emitLoaded();
          } catch (_) {
            if (!_isActive(requestId)) return;

            goalsFailed = true;

            emit(
              const HistoryError(
                'Unable to load nutrition goals.',
              ),
            );
          }
        },
        onError: (Object error) {
          if (!_isActive(requestId)) return;

          goalsFailed = true;

          emit(
            const HistoryError(
              'Unable to load nutrition goals.',
            ),
          );
        },
      );

      // ==============================
      // Live meal history
      // ==============================

      _subscription = mealRepository
          .watchMealsByDateRange(
        rangeStart.toUtc(),
        rangeEnd.toUtc(),
      )
          .listen(
            (meals) {
          if (!_isActive(requestId)) return;

          try {
            checkSession();

            currentMeals = meals;
            hasMeals = true;
            mealsFailed = false;

            emitLoaded();
          } catch (_) {
            if (!_isActive(requestId)) return;

            mealsFailed = true;

            emit(
              const HistoryError(
                'Unable to load meal history.',
              ),
            );
          }
        },
        onError: (Object error) {
          if (!_isActive(requestId)) return;

          mealsFailed = true;

          emit(
            const HistoryError(
              'Unable to load meal history.',
            ),
          );
        },
      );
    } catch (_) {
      if (!_isActive(requestId)) return;

      final failedRequest = ++_requestId;

      try {
        await _cancelSubscriptions();
      } catch (_) {
        // Failed subscriptions have been invalidated.
      }

      if (_isActive(failedRequest)) {
        emit(
          const HistoryError(
            'Unable to load meal history.',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _requestId++;

    try {
      await _cancelSubscriptions();
    } finally {
      await super.close();
    }
  }
}
