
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

  StreamSubscription<List<FavoriteItemEntity>>?
  _favoritesSub;

  int _requestId = 0;
  int _favoritesRevision = 0;

  bool _isTogglingFavorite = false;
  bool _isClosing = false;

  RecipeDetailsCubit({
    required this.getRecipeDetailsUseCase,
    required this.favoritesRepository,
    required this.toggleFavoriteUseCase,
    required this.updateMealUseCase,
  }) : super(const RecipeDetailsState());

  Future<void> loadRecipe(String recipeId) async {
    if (isClosed || _isClosing) return;

    final requestId = ++_requestId;

    emit(
      const RecipeDetailsState().copyWith(
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final previousSubscription = _favoritesSub;
      _favoritesSub = null;

      await previousSubscription?.cancel();

      if (!_isCurrentRequest(requestId)) return;

      final recipe =
      await getRecipeDetailsUseCase(recipeId);

      if (!_isCurrentRequest(requestId)) return;

      if (recipe == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage:
            'Recipe could not be found.',
          ),
        );

        return;
      }

      // Display recipe independently of favorites.

      emit(
        state.copyWith(
          isLoading: false,
          recipe: recipe,
          isSaved: false,
        ),
      );

      await _loadFavoriteStatus(
        recipeId: recipe.id,
        requestId: requestId,
      );
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage:
          'Failed to load recipe details.',
        ),
      );
    }
  }

  Future<void> _loadFavoriteStatus({
    required String recipeId,
    required int requestId,
  }) async {
    if (!_isCurrentRequest(requestId)) return;

    final revision = _favoritesRevision;

    try {
      _favoritesSub =
          favoritesRepository.watchFavorites().listen(
                (items) {
              if (!_isCurrentRequest(requestId)) return;

              _favoritesRevision++;

              final saved = items.any(
                    (item) =>
                item.id == recipeId &&
                    item.type == FavoriteType.recipe,
              );

              if (state.isSaved != saved) {
                emit(
                  state.copyWith(
                    isSaved: saved,
                  ),
                );
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!_isCurrentRequest(requestId)) return;

              _favoritesRevision++;

              emit(
                state.copyWith(
                  isSaved: false,
                  errorMessage:
                  'Failed to load favorite status.',
                ),
              );
            },
          );

      final isSaved =
      await favoritesRepository.isFavorite(
        id: recipeId,
        type: FavoriteType.recipe,
      );

      if (!_isCurrentRequest(requestId) ||
          revision != _favoritesRevision) {
        return;
      }

      emit(
        state.copyWith(
          isSaved: isSaved,
        ),
      );
    } catch (_) {
      if (!_isCurrentRequest(requestId) ||
          revision != _favoritesRevision) {
        return;
      }

      emit(
        state.copyWith(
          isSaved: false,
          errorMessage:
          'Failed to load favorite status.',
        ),
      );
    }
  }

  Future<bool> toggleSaveRecipe() async {
    if (isClosed ||
        _isClosing ||
        _isTogglingFavorite) {
      return state.isSaved;
    }

    final recipe = state.recipe;

    if (recipe == null) return false;

    final requestId = _requestId;
    final revision = _favoritesRevision;

    _isTogglingFavorite = true;
    emit(state.copyWith(clearError: true));

    final favoriteItem = FavoriteItemEntity(
      id: recipe.id,
      type: FavoriteType.recipe,
      title: recipe.title,
      subtitle:
      '${recipe.calories} kcal · '
          '${recipe.proteinGrams}g protein',
      emoji: recipe.emoji,
      calories: recipe.calories,
      proteinGrams: recipe.proteinGrams,
    );

    try {
      final isNowSaved =
      await toggleFavoriteUseCase(favoriteItem);

      if (!_isCurrentRequest(requestId)) {
        return state.isSaved;
      }

      if (revision == _favoritesRevision &&
          state.recipe?.id == recipe.id) {
        emit(
          state.copyWith(
            isSaved: isNowSaved,
            clearError: true,
          ),
        );
      }

      return state.isSaved;
    } catch (_) {
      if (_isCurrentRequest(requestId) &&
          revision == _favoritesRevision) {
        emit(
          state.copyWith(
            errorMessage:
            'Failed to update favorite.',
          ),
        );
      }

      return state.isSaved;
    } finally {
      _isTogglingFavorite = false;
    }
  }

  Future<MealEntity?> addToMealPlan() async {
    if (isClosed ||
        _isClosing ||
        state.isAddingToMealPlan) {
      return null;
    }

    final recipe = state.recipe;

    if (recipe == null) return null;

    final requestId = _requestId;

    emit(
      state.copyWith(
        isAddingToMealPlan: true,
        clearError: true,
      ),
    );

    try {
      final meal =
      await updateMealUseCase.addRecipeToMealPlan(
        recipe,
      );

      if (!_isCurrentRequest(requestId)) {
        return null;
      }

      emit(
        state.copyWith(
          isAddingToMealPlan: false,
        ),
      );

      return meal;
    } catch (_) {
      if (_isCurrentRequest(requestId)) {
        emit(
          state.copyWith(
            isAddingToMealPlan: false,
            errorMessage:
            'Failed to add recipe to meal plan.',
          ),
        );
      }

      return null;
    }
  }

  bool _isCurrentRequest(int requestId) {
    return !isClosed &&
        !_isClosing &&
        requestId == _requestId;
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _requestId++;

    final subscription = _favoritesSub;
    _favoritesSub = null;

    await subscription?.cancel();

    return super.close();
  }
}
