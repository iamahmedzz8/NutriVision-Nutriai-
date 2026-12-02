import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

import '../../domain/repositories/ai_repository.dart';
import 'nutri_ai_state.dart';

class NutriAiCubit extends Cubit<NutriAiState> {
  final AiRepository _repository;
  final UpdateMealUseCase _updateMealUseCase;

  NutriAiCubit(this._repository, this._updateMealUseCase)
      : super(const NutriAiState());

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final withUserMessage = [
      ...state.messages,
      ChatMessage(text: trimmed, isUser: true),
    ];

    emit(state.copyWith(
      status: NutriAiStatus.loading,
      messages: withUserMessage,
      clearError: true,
    ));

    try {
      final reply = await _repository.sendMessage(message: trimmed);
      emit(state.copyWith(
        status: NutriAiStatus.success,
        messages: [
          ...withUserMessage,
          ChatMessage(text: reply, isUser: false),
        ],
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not get a reply. Try again.',
      ));
    }
  }

  Future<void> retry() async {
    if (state.isLoading || state.messages.isEmpty) return;

    final last = state.messages.last;
    if (!last.isUser) return;

    emit(state.copyWith(status: NutriAiStatus.loading, clearError: true));

    try {
      final reply = await _repository.sendMessage(message: last.text);
      emit(state.copyWith(
        status: NutriAiStatus.success,
        messages: [
          ...state.messages,
          ChatMessage(text: reply, isUser: false),
        ],
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not get a reply. Try again.',
      ));
    }
  }

  Future<void> generatePlan(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    emit(state.copyWith(status: NutriAiStatus.loading, clearError: true));

    try {
      final plan = await _repository.generateMealPlan(prompt: trimmed);
      emit(state.copyWith(status: NutriAiStatus.success, plan: plan));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not generate a plan. Try again.',
      ));
    }
  }

  Future<void> loadRecommendations(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    emit(state.copyWith(status: NutriAiStatus.loading, clearError: true));

    try {
      final items = await _repository.getRecommendations(prompt: trimmed);
      emit(state.copyWith(
        status: NutriAiStatus.success,
        recommendations: items,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not load recommendations. Try again.',
      ));
    }
  }

  /// Moves one recommendation to the end of the list (cycles through them).
  void swapRecommendation(String recipeId) {
    final list = List<RecipeEntity>.from(state.recommendations);
    final index = list.indexWhere((r) => r.id == recipeId);
    if (index < 0 || list.length < 2) return;

    list.add(list.removeAt(index));
    emit(state.copyWith(recommendations: list));
  }

  /// Same chain as RecipeDetailsCubit: UpdateMealUseCase.addRecipeToMealPlan.
  /// Returns the planned meal, or null if it failed or one add is running.
  Future<MealEntity?> addRecommendationToMealPlan(RecipeEntity recipe) async {
    if (state.addingRecipeId != null) return null;

    emit(state.copyWith(addingRecipeId: recipe.id));

    try {
      final meal = await _updateMealUseCase.addRecipeToMealPlan(recipe);
      if (!isClosed) emit(state.copyWith(clearAdding: true));
      return meal;
    } catch (_) {
      if (!isClosed) emit(state.copyWith(clearAdding: true));
      return null;
    }
  }
}
