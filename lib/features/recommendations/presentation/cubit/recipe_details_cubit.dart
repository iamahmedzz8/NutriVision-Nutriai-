import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:nutrivision/features/favorites/domain/usecases/toggle_favorite_usecase.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/recommendations/domain/usecases/get_recipe_details_usecase.dart';
import 'package:nutrivision/features/recommendations/presentation/cubit/recipe_details_state.dart';

class RecipeDetailsCubit extends Cubit<RecipeDetailsState> {
  final GetRecipeDetailsUseCase getRecipeDetailsUseCase;
  final FavoritesRepository favoritesRepository;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final UpdateMealUseCase updateMealUseCase;

  StreamSubscription<List<FavoriteItemEntity>>? _favoritesSub;

  RecipeDetailsCubit({
    required this.getRecipeDetailsUseCase,
    required this.favoritesRepository,
    required this.toggleFavoriteUseCase,
    required this.updateMealUseCase,
  }) : super(const RecipeDetailsState());

  Future<void> loadRecipe(String recipeId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final recipe = await getRecipeDetailsUseCase(recipeId);
      if (recipe == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Recipe could not be found.',
          ),
        );
        return;
      }

      final isSaved = await favoritesRepository.isFavorite(
        id: recipe.id,
        type: FavoriteType.recipe,
      );

      _favoritesSub?.cancel();
      _favoritesSub = favoritesRepository.watchFavorites().listen((items) {
        final saved = items.any(
          (item) => item.id == recipe.id && item.type == FavoriteType.recipe,
        );
        if (!isClosed && state.isSaved != saved) {
          emit(state.copyWith(isSaved: saved));
        }
      });

      emit(state.copyWith(isLoading: false, recipe: recipe, isSaved: isSaved));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load recipe details.',
        ),
      );
    }
  }

  Future<bool> toggleSaveRecipe() async {
    final recipe = state.recipe;
    if (recipe == null) return false;

    final favoriteItem = FavoriteItemEntity(
      id: recipe.id,
      type: FavoriteType.recipe,
      title: recipe.title,
      subtitle: '${recipe.calories} kcal · ${recipe.proteinGrams}g protein',
      emoji: recipe.emoji,
      calories: recipe.calories,
      proteinGrams: recipe.proteinGrams,
    );

    final isNowSaved = await toggleFavoriteUseCase(favoriteItem);
    if (!isClosed) {
      emit(state.copyWith(isSaved: isNowSaved));
    }
    return isNowSaved;
  }

  Future<MealEntity?> addToMealPlan() async {
    final recipe = state.recipe;
    if (recipe == null) return null;

    emit(state.copyWith(isAddingToMealPlan: true));
    try {
      final meal = await updateMealUseCase.addRecipeToMealPlan(recipe);
      if (!isClosed) {
        emit(state.copyWith(isAddingToMealPlan: false));
      }
      return meal;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isAddingToMealPlan: false,
            errorMessage: 'Failed to add recipe to meal plan.',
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
