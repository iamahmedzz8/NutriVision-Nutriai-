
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

  int _requestId = 0;
  int _mealRevision = 0;

  bool _isClosing = false;
  bool _isUpdating = false;

  MealDetailsCubit({
    required this.getMealDetailsUseCase,
    required this.updateMealUseCase,
  }) : super(const MealDetailsState());

  bool _isCurrentRequest(int requestId) {
    return !isClosed &&
        !_isClosing &&
        requestId == _requestId;
  }

  // ==============================
  // Load meal
  // ==============================

  Future<void> loadMeal(String mealId) async {
    if (isClosed || _isClosing) return;

    final requestId = ++_requestId;

    _mealRevision = 0;

    emit(
      const MealDetailsState().copyWith(
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final previousSubscription = _mealSub;

      _mealSub = null;

      await previousSubscription?.cancel();

      if (!_isCurrentRequest(requestId)) return;

      final meal =
      await getMealDetailsUseCase(mealId);

      if (!_isCurrentRequest(requestId)) return;

      if (meal == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Meal could not be found.',
          ),
        );

        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          meal: meal,
          clearError: true,
        ),
      );

      _mealSub = getMealDetailsUseCase
          .watch(mealId)
          .listen(
            (updatedMeal) {
          if (!_isCurrentRequest(requestId)) {
            return;
          }

          _mealRevision++;

          emit(
            state.copyWith(
              meal: updatedMeal,
              clearError: true,
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!_isCurrentRequest(requestId)) {
            return;
          }

          emit(
            state.copyWith(
              errorMessage:
              'Failed to load meal details.',
            ),
          );
        },
      );
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage:
          'Failed to load meal details.',
        ),
      );
    }
  }

  // ==============================
  // Shared meal update handling
  // ==============================

  Future<void> _updateMeal({
    required Future<MealEntity> Function(
        MealEntity meal,
        ) operation,
    required String errorMessage,
  }) async {
    if (isClosed ||
        _isClosing ||
        _isUpdating ||
        state.isLoading) {
      return;
    }

    final meal = state.meal;

    if (meal == null) return;

    final requestId = _requestId;
    final revision = _mealRevision;

    _isUpdating = true;

    emit(
      state.copyWith(clearError: true),
    );

    try {
      final updatedMeal =
      await operation(meal);

      if (!_isCurrentRequest(requestId)) return;

      if (state.meal?.id != meal.id) return;

      // Preserve newer updates from the meal stream.
      if (revision == _mealRevision) {
        emit(
          state.copyWith(
            meal: updatedMeal,
            clearError: true,
          ),
        );
      }
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          errorMessage: errorMessage,
        ),
      );
    } finally {
      _isUpdating = false;
    }
  }

  // ==============================
  // Remove food
  // ==============================

  Future<void> removeFood(String foodId) {
    return _updateMeal(
      operation: (meal) =>
          updateMealUseCase.removeFood(
            mealId: meal.id,
            foodId: foodId,
          ),
      errorMessage: 'Failed to remove food.',
    );
  }

  // ==============================
  // Update meal information
  // ==============================

  Future<void> updateMealInfo({
    required String name,
    required String mealType,
    required String timeLabel,
  }) {
    return _updateMeal(
      operation: (meal) =>
          updateMealUseCase.updateInfo(
            mealId: meal.id,
            name: name,
            mealType: mealType,
            timeLabel: timeLabel,
          ),
      errorMessage: 'Failed to update meal.',
    );
  }

  // ==============================
  // Scale servings
  // ==============================

  Future<void> scaleServings(
      double multiplier,
      ) {
    return _updateMeal(
      operation: (meal) =>
          updateMealUseCase.scaleServings(
            mealId: meal.id,
            multiplier: multiplier,
          ),
      errorMessage: 'Failed to scale servings.',
    );
  }

  // ==============================
  // Dispose
  // ==============================

  @override
  Future<void> close() async {
    _isClosing = true;
    _requestId++;

    final subscription = _mealSub;

    _mealSub = null;

    await subscription?.cancel();

    await super.close();
  }
}
