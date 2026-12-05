
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

abstract class HomeMealsSource {
  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      );
}

abstract class HomeWaterSource {
  Stream<int> watchWater(String dayId);

  Future<int> addWater(
      String dayId,
      int deltaMl,
      );
}

class HomeCubit extends Cubit<HomeState> {
  final HomeMealsSource mealsSource;
  final HomeWaterSource waterSource;
  final DateTime Function() now;

  final Stream<String?>? sessionChanges;

  StreamSubscription<List<MealEntity>>? _mealsSub;
  StreamSubscription<int>? _waterSub;
  StreamSubscription<String?>? _sessionSub;

  Timer? _dayTimer;

  String? _activeDay;
  String? _activeUid;

  int _generation = 0;
  int _sessionGeneration = 0;

  bool _closing = false;
  bool _waterUpdating = false;

  HomeCubit({
    required this.mealsSource,
    required this.waterSource,
    this.sessionChanges,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now,
        super(const HomeState());

  bool _isActive(int generation) {
    return !_closing &&
        !isClosed &&
        generation == _generation;
  }

  /// Local day represented as a half-open UTC interval.
  static (DateTime, DateTime) dayRangeUtc(
      DateTime local,
      ) {
    final start = DateTime(
      local.year,
      local.month,
      local.day,
    ).toUtc();

    final end = DateTime(
      local.year,
      local.month,
      local.day + 1,
    ).toUtc();

    return (start, end);
  }

  static String dayId(DateTime local) =>
      '${local.year}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')}';

  void start() {
    if (_closing || isClosed) return;

    final sessionGeneration = ++_sessionGeneration;

    final previousSession = _sessionSub;

    _sessionSub = null;

    unawaited(previousSession?.cancel());

    _dayTimer?.cancel();

    _activeDay = null;
    _activeUid = null;

    // Immediately invalidate subscriptions from the old session.
    unawaited(_cancelDataSubscriptions());

    emit(
      const HomeState(
        status: HomeStatus.loading,
      ),
    );

    final sessions = sessionChanges;

    // Existing unit tests can continue using fake sources
    // without providing an authentication stream.
    if (sessions == null) {
      unawaited(_loadDay());
      return;
    }

    _sessionSub = sessions.distinct().listen(
          (uid) {
        if (_closing ||
            isClosed ||
            sessionGeneration != _sessionGeneration) {
          return;
        }

        _activeUid = uid;
        _activeDay = null;

        if (uid == null) {
          unawaited(_cancelDataSubscriptions());

          emit(
            const HomeState(
              status: HomeStatus.empty,
            ),
          );

          return;
        }

        unawaited(_loadDay());
      },
      onError: (Object error, StackTrace stackTrace) {
        if (_closing ||
            isClosed ||
            sessionGeneration != _sessionGeneration) {
          return;
        }

        _activeUid = null;
        _activeDay = null;

        unawaited(_cancelDataSubscriptions());

        emit(
          const HomeState(
            status: HomeStatus.error,
            errorMessage: 'Failed to load account session.',
          ),
        );
      },
    );

    // Check for a new local day while the dashboard is active.
    _dayTimer = Timer.periodic(
      const Duration(minutes: 1),
          (_) {
        if (_closing || isClosed) return;
        if (_activeUid == null) return;

        if (_activeDay != dayId(now())) {
          unawaited(_loadDay());
        }
      },
    );
  }

  Future<void> _loadDay() async {
    if (_closing || isClosed) return;

    final cancellation = _cancelDataSubscriptions();
    final generation = _generation;

    final current = now();
    final currentDay = dayId(current);

    _activeDay = currentDay;

    emit(
      const HomeState(
        status: HomeStatus.loading,
      ),
    );

    try {
      await cancellation;

      if (!_isActive(generation)) return;

      final (startUtc, endUtc) =
      dayRangeUtc(current);

      _mealsSub = mealsSource
          .watchMealsByDateRange(startUtc, endUtc)
          .listen(
            (meals) {
          if (!_isActive(generation)) return;

          emit(
            state.copyWith(
              meals: meals,
              status: meals.isEmpty
                  ? HomeStatus.empty
                  : HomeStatus.success,
              clearError: true,
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!_isActive(generation)) return;

          emit(
            state.copyWith(
              status: HomeStatus.error,
              errorMessage: 'Failed to load meals.',
            ),
          );
        },
      );

      _waterSub = waterSource
          .watchWater(currentDay)
          .listen(
            (ml) {
          if (!_isActive(generation)) return;

          emit(
            state.copyWith(
              waterMl: ml,
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!_isActive(generation)) return;

          emit(
            state.copyWith(
              errorMessage: 'Failed to load water.',
            ),
          );
        },
      );
    } catch (_) {
      if (!_isActive(generation)) return;

      unawaited(_cancelDataSubscriptions());

      emit(
        const HomeState(
          status: HomeStatus.error,
          errorMessage: 'Failed to load dashboard.',
        ),
      );
    }
  }

  Future<void> addWater(int deltaMl) async {
    if (_closing ||
        isClosed ||
        _waterUpdating ||
        deltaMl <= 0) {
      return;
    }

    if (sessionChanges != null && _activeUid == null) {
      return;
    }

    final currentDay = dayId(now());

    if (_activeDay != currentDay) {
      await _loadDay();
    }

    if (_closing ||
        isClosed ||
        _waterUpdating ||
        _activeDay != currentDay) {
      return;
    }

    if (sessionChanges != null && _activeUid == null) {
      return;
    }

    final generation = _generation;

    _waterUpdating = true;

    try {
      final updatedWater = await waterSource.addWater(
        currentDay,
        deltaMl,
      );

      if (!_isActive(generation)) return;

      emit(
        state.copyWith(
          waterMl: updatedWater,
          clearError: true,
        ),
      );
    } catch (_) {
      if (!_isActive(generation)) return;

      emit(
        state.copyWith(
          errorMessage: 'Failed to update water.',
        ),
      );
    } finally {
      if (_isActive(generation)) {
        _waterUpdating = false;
      }
    }
  }

  Future<void> _cancelDataSubscriptions() async {
    _generation++;

    _waterUpdating = false;

    final meals = _mealsSub;
    final water = _waterSub;

    _mealsSub = null;
    _waterSub = null;

    await Future.wait<void>([
      if (meals != null) meals.cancel(),
      if (water != null) water.cancel(),
    ]);
  }

  Future<void> stop() async {
    _sessionGeneration++;

    _dayTimer?.cancel();
    _dayTimer = null;

    final session = _sessionSub;

    _sessionSub = null;

    _activeUid = null;
    _activeDay = null;

    await Future.wait<void>([
      if (session != null) session.cancel(),
      _cancelDataSubscriptions(),
    ]);
  }

  @override
  Future<void> close() async {
    _closing = true;

    await stop();

    await super.close();
  }
}
