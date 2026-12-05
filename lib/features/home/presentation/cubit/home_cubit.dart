import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

/// Minimal contracts so HomeCubit can be tested with fakes.
/// Later: back them with MealRepository / HydrationRepository.
abstract class HomeMealsSource {
  Stream<List<MealEntity>> watchMealsByDateRange(
    DateTime startUtc,
    DateTime endUtc,
  );
}

abstract class HomeWaterSource {
  Stream<int> watchWater(String dayId);
  Future<int> addWater(String dayId, int deltaMl);
}

class HomeCubit extends Cubit<HomeState> {
  final HomeMealsSource mealsSource;
  final HomeWaterSource waterSource;
  final DateTime Function() now;

  StreamSubscription<List<MealEntity>>? _mealsSub;
  StreamSubscription<int>? _waterSub;

  HomeCubit({
    required this.mealsSource,
    required this.waterSource,
    DateTime Function()? now,
  })  : now = now ?? DateTime.now,
        super(const HomeState());

  /// Local day range as a half-open UTC interval [start, end).
  static (DateTime, DateTime) dayRangeUtc(DateTime local) {
    final start = DateTime(local.year, local.month, local.day).toUtc();
    final end = DateTime(local.year, local.month, local.day + 1).toUtc();
    return (start, end);
  }

  static String dayId(DateTime local) =>
      '${local.year}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')}';
  void start() {
    stop();
    emit(const HomeState(status: HomeStatus.loading));

    final current = now();
    final (startUtc, endUtc) = dayRangeUtc(current);

    _mealsSub = mealsSource.watchMealsByDateRange(startUtc, endUtc).listen(
      (meals) {
        if (isClosed) return;
        emit(state.copyWith(
          meals: meals,
          status: meals.isEmpty ? HomeStatus.empty : HomeStatus.success,
          clearError: true,
        ));
      },
      onError: (_) {
        if (isClosed) return;
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'Failed to load meals.',
        ));
      },
    );

    _waterSub = waterSource.watchWater(dayId(current)).listen(
      (ml) {
        if (isClosed) return;
        emit(state.copyWith(waterMl: ml));
      },
      onError: (_) {
        if (isClosed) return;
        emit(state.copyWith(errorMessage: 'Failed to load water.'));
      },
    );
  }

  Future<void> addWater(int deltaMl) async {
    try {
      await waterSource.addWater(dayId(now()), deltaMl);
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Failed to update water.'));
      }
    }
  }

  /// Call on logout / account switch.
  Future<void> stop() async {
    final meals = _mealsSub;
    final water = _waterSub;
    _mealsSub = null;
    _waterSub = null;
    await meals?.cancel();
    await water?.cancel();
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}

