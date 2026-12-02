import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';

import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

import '../../domain/repositories/ai_repository.dart';
import 'nutri_ai_state.dart';

class NutriAiCubit extends Cubit<NutriAiState> {
  final AiRepository _repository;
  final UpdateMealUseCase _updateMealUseCase;

  /// Round-robin cursor for "Swap Meal": each press swaps the next slot.
  int _swapCursor = 0;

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
    } catch (error, stack) {
      debugPrint('[NutriAI] sendMessage failed: $error');
      debugPrint('$stack');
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
    } catch (error, stack) {
      debugPrint('[NutriAI] retry failed: $error');
      debugPrint('$stack');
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
      _swapCursor = 0;
      emit(state.copyWith(
        status: NutriAiStatus.success,
        plan: plan,
        planSaved: false,
      ));
    } catch (error, stack) {
      debugPrint('[NutriAI] generatePlan failed: $error');
      debugPrint('$stack');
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
    } catch (error, stack) {
      debugPrint('[NutriAI] loadRecommendations failed: $error');
      debugPrint('$stack');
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
    } catch (error, stack) {
      debugPrint('[NutriAI] addRecommendationToMealPlan failed: $error');
      debugPrint('$stack');
      if (!isClosed) emit(state.copyWith(clearAdding: true));
      return null;
    }
  }

  static String _mealEmoji(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return '\u{1F963}';
      case 'lunch':
        return '\u{1F357}';
      case 'dinner':
        return '\u{1F41F}';
      case 'snack':
      case 'snacks':
        return '\u{1F34E}';
      default:
        return '\u{1F37D}';
    }
  }

  static MealFoodItemEntity _itemFrom(PlannedFood food) {
    final grams = food.grams <= 0 ? 100.0 : food.grams;
    double per100(num total) => total / grams * 100;

    final slug = food.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');

    return MealFoodItemEntity(
      food: FoodItemEntity(
        id: 'plan_$slug',
        name: food.name,
        preparation: '',
        emoji: _mealEmoji('snack'),
        category: 'Meal plan',
        servingLabel: '${grams.round()} g',
        defaultServingGrams: grams,
        caloriesPer100g: per100(food.calories),
        proteinPer100g: per100(food.proteinGrams),
        carbsPer100g: per100(food.carbsGrams),
        fatPer100g: per100(food.fatGrams),
        source: FoodSource.manual,
      ),
      servingGrams: grams,
    );
  }

  /// Replaces the next meal of the shown day with another one from the
  /// datasource. Returns the new meal, or null when it failed or the demo data
  /// has no alternative for that slot.
  Future<PlannedMeal?> swapNextMeal() async {
    final plan = state.plan;
    if (plan == null || plan.days.isEmpty || state.swappingMeal) return null;

    final day = plan.days.first;
    if (day.meals.isEmpty) return null;

    final index = _swapCursor % day.meals.length;
    final target = day.meals[index];

    emit(state.copyWith(swappingMeal: true));

    try {
      final replacement = await _repository.swapMeal(
        planId: plan.id,
        mealType: target.type,
        currentFoodNames: [for (final food in target.foods) food.name],
      );

      final meals = List<PlannedMeal>.from(day.meals)..[index] = replacement;
      final days = List<PlannedDay>.from(plan.days)
        ..[0] = PlannedDay(dayNumber: day.dayNumber, meals: meals);

      _swapCursor++;

      emit(state.copyWith(
        plan: MealPlanEntity(
          id: plan.id,
          title: plan.title,
          days: days,
          createdAt: plan.createdAt,
        ),
        clearSwapping: true,
        planSaved: false,
      ));

      return replacement;
    } catch (error, stack) {
      debugPrint('[NutriAI] swapNextMeal failed: $error');
      debugPrint('$stack');
      if (!isClosed) emit(state.copyWith(clearSwapping: true));
      return null;
    }
  }

  /// Saves every planned meal of the plan as a planned meal (not consumed).
  /// Ids are deterministic, so saving again overwrites instead of duplicating.
  /// Returns how many meals were stored (0 on failure).
  Future<int> savePlan() async {
    final plan = state.plan;
    if (plan == null || plan.days.isEmpty) return 0;
    if (state.savingPlan || state.planSaved) return 0;

    emit(state.copyWith(savingPlan: true));

    try {
      var saved = 0;

      for (final day in plan.days) {
        for (final meal in day.meals) {
          await _updateMealUseCase.addPlannedMeal(
            id: 'meal_plan_${plan.id}_d${day.dayNumber}_${meal.type}',
            name: meal.foods.map((food) => food.name).join(', '),
            mealType: 'Planned Meal',
            emoji: _mealEmoji(meal.type),
            items: [for (final food in meal.foods) _itemFrom(food)],
          );
          saved++;
        }
      }

      if (!isClosed) {
        emit(state.copyWith(clearSaving: true, planSaved: true));
      }
      return saved;
    } catch (error, stack) {
      debugPrint('[NutriAI] savePlan failed: $error');
      debugPrint('$stack');
      if (!isClosed) emit(state.copyWith(clearSaving: true));
      return 0;
    }
  }
}
