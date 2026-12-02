import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/get_meal_details_usecase.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/meal_tracking/presentation/cubit/meal_details_state.dart';

class MealDetailsCubit extends Cubit<MealDetailsState> {
  final GetMealDetailsUseCase getMealDetailsUseCase;
  final UpdateMealUseCase updateMealUseCase;

  StreamSubscription<MealEntity>? _mealSub;

  MealDetailsCubit({
    required this.getMealDetailsUseCase,
    required this.updateMealUseCase,
  }) : super(const MealDetailsState());

  Future<void> loadMeal(String mealId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final meal = await getMealDetailsUseCase(mealId);
      if (meal == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Meal could not be found.',
          ),
        );
        return;
      }

      _mealSub?.cancel();
      _mealSub = getMealDetailsUseCase.watch(mealId).listen((updatedMeal) {
        if (!isClosed) {
          emit(state.copyWith(meal: updatedMeal));
        }
      });

      emit(state.copyWith(isLoading: false, meal: meal));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load meal details.',
        ),
      );
    }
  }

  Future<void> removeFood(String foodId) async {
    final meal = state.meal;
    if (meal == null) return;

    try {
      final updatedMeal = await updateMealUseCase.removeFood(
        mealId: meal.id,
        foodId: foodId,
      );
      if (!isClosed) {
        emit(state.copyWith(meal: updatedMeal, clearError: true));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Failed to remove food.'));
      }
    }
  }

  Future<void> updateMealInfo({
    required String name,
    required String mealType,
    required String timeLabel,
  }) async {
    final meal = state.meal;
    if (meal == null) return;

    try {
      final updatedMeal = await updateMealUseCase.updateInfo(
        mealId: meal.id,
        name: name,
        mealType: mealType,
        timeLabel: timeLabel,
      );
      if (!isClosed) {
        emit(state.copyWith(meal: updatedMeal, clearError: true));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Failed to update meal.'));
      }
    }
  }

  Future<void> scaleServings(double multiplier) async {
    final meal = state.meal;
    if (meal == null) return;

    try {
      final updatedMeal = await updateMealUseCase.scaleServings(
        mealId: meal.id,
        multiplier: multiplier,
      );
      if (!isClosed) {
        emit(state.copyWith(meal: updatedMeal, clearError: true));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Failed to scale servings.'));
      }
    }
  }

  @override
  Future<void> close() async {
    await _mealSub?.cancel();
    return super.close();
  }
}