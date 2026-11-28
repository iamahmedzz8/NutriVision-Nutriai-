import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:nutrivision/features/favorites/domain/usecases/toggle_favorite_usecase.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/get_food_details_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/food_details_state.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';

class FoodDetailsCubit extends Cubit<FoodDetailsState> {
  final GetFoodDetailsUseCase getFoodDetailsUseCase;
  final FavoritesRepository favoritesRepository;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final UpdateMealUseCase updateMealUseCase;

  StreamSubscription<List<FavoriteItemEntity>>? _favoritesSub;

  FoodDetailsCubit({
    required this.getFoodDetailsUseCase,
    required this.favoritesRepository,
    required this.toggleFavoriteUseCase,
    required this.updateMealUseCase,
  }) : super(const FoodDetailsState());

  Future<void> loadFood({
    required String foodId,
    FoodItemEntity? initialFood,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final food = initialFood ?? await getFoodDetailsUseCase(foodId);
      if (food == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Food item could not be found.',
          ),
        );
        return;
      }

      final isFav = await favoritesRepository.isFavorite(
        id: food.id,
        type: FavoriteType.food,
      );

      _favoritesSub?.cancel();
      _favoritesSub = favoritesRepository.watchFavorites().listen((items) {
        final stillFavorite = items.any(
          (item) => item.id == food.id && item.type == FavoriteType.food,
        );
        if (!isClosed && state.isFavorite != stillFavorite) {
          emit(state.copyWith(isFavorite: stillFavorite));
        }
      });

      emit(
        state.copyWith(
          isLoading: false,
          food: food,
          servingGrams: food.detailServingGrams,
          isFavorite: isFav,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load food details.',
        ),
      );
    }
  }

  void updateServingGrams(double grams) {
    final clamped = grams.clamp(10, 1500).toDouble();
    emit(state.copyWith(servingGrams: clamped));
  }

  Future<bool> toggleFavorite() async {
    final food = state.food;
    if (food == null) return false;

    final favoriteItem = FavoriteItemEntity(
      id: food.id,
      type: FavoriteType.food,
      title: food.name,
      subtitle:
          '${food.defaultCalories} kcal · ${food.defaultProtein}g protein',
      emoji: food.emoji,
      calories: food.defaultCalories,
      proteinGrams: food.defaultProtein,
    );

    final isNowFav = await toggleFavoriteUseCase(favoriteItem);
    if (!isClosed) {
      emit(state.copyWith(isFavorite: isNowFav));
    }
    return isNowFav;
  }

  Future<MealEntity?> addToMeal({String? mealId}) async {
    final food = state.food;
    if (food == null) return null;

    emit(state.copyWith(isAddingToMeal: true));
    try {
      final updatedMeal = await updateMealUseCase.addFood(
        mealId: mealId ?? MealMockDataSource.defaultMealId,
        food: food,
        servingGrams: state.servingGrams,
      );
      if (!isClosed) {
        emit(state.copyWith(isAddingToMeal: false));
      }
      return updatedMeal;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isAddingToMeal: false,
            errorMessage: 'Failed to add food to meal.',
          ),
        );
      }
      return null;
    }
  }

  @override
  Future<void> close() async {
    await _favoritesSub?.cancel();
    return super.close();
  }
}
