
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/ai/domain/repositories/meal_plan_repository.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

import '../../domain/repositories/ai_repository.dart';
import 'nutri_ai_state.dart';

class NutriAiCubit extends Cubit<NutriAiState> {
  final AiRepository _repository;
  final UpdateMealUseCase _updateMealUseCase;
  final MealPlanRepository _mealPlanRepository;

  int _swapCursor = 0;

  NutriAiCubit(
      this._repository,
      this._updateMealUseCase,
      this._mealPlanRepository,
      ) : super(const NutriAiState());

  // ==============================
  // AI Chat
  // ==============================

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();

    if (isClosed ||
        trimmed.isEmpty ||
        state.isLoading) {
      return;
    }

    final withUserMessage = [
      ...state.messages,
      ChatMessage(
        text: trimmed,
        isUser: true,
      ),
    ];

    emit(
      state.copyWith(
        status: NutriAiStatus.loading,
        messages: withUserMessage,
        clearError: true,
      ),
    );

    try {
      final reply = await _repository.sendMessage(
        message: trimmed,
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          status: NutriAiStatus.success,
          messages: [
            ...withUserMessage,
            ChatMessage(
              text: reply,
              isUser: false,
            ),
          ],
        ),
      );
    } catch (_) {
      if (isClosed) return;

      debugPrint('[NutriAI] sendMessage failed');

      emit(
        state.copyWith(
          status: NutriAiStatus.failure,
          errorMessage:
          'Could not get a reply. Try again.',
        ),
      );
    }
  }

  // ==============================
  // Retry Chat
  // ==============================

  Future<void> retry() async {
    if (isClosed ||
        state.isLoading ||
        state.messages.isEmpty) {
      return;
    }

    final last = state.messages.last;

    if (!last.isUser) return;

    emit(
      state.copyWith(
        status: NutriAiStatus.loading,
        clearError: true,
      ),
    );

    try {
      final reply = await _repository.sendMessage(
        message: last.text,
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          status: NutriAiStatus.success,
          messages: [
            ...state.messages,
            ChatMessage(
              text: reply,
              isUser: false,
            ),
          ],
        ),
      );
    } catch (_) {
      if (isClosed) return;

      debugPrint('[NutriAI] retry failed');

      emit(
        state.copyWith(
          status: NutriAiStatus.failure,
          errorMessage:
          'Could not get a reply. Try again.',
        ),
      );
    }
  }

  // ==============================
  // Generate Meal Plan
  // ==============================

  Future<void> generatePlan(String prompt) async {
    final trimmed = prompt.trim();

    if (isClosed ||
        trimmed.isEmpty ||
        state.isLoading ||
        state.savingPlan ||
        state.swappingMeal) {
      return;
    }

    emit(
      state.copyWith(
        status: NutriAiStatus.loading,
        clearError: true,
      ),
    );

    try {
      final plan = await _repository.generateMealPlan(
        prompt: trimmed,
      );

      if (isClosed) return;

      _swapCursor = 0;

      emit(
        state.copyWith(
          status: NutriAiStatus.success,
          plan: plan,
          planSaved: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;

      debugPrint('[NutriAI] generatePlan failed');

      emit(
        state.copyWith(
          status: NutriAiStatus.failure,
          errorMessage:
          'Could not generate a plan. Try again.',
        ),
      );
    }
  }

  // ==============================
  // Recommendations
  // ==============================

  Future<void> loadRecommendations(String prompt) async {
    final trimmed = prompt.trim();

    if (isClosed ||
        trimmed.isEmpty ||
        state.isLoading) {
      return;
    }

    emit(
      state.copyWith(
        status: NutriAiStatus.loading,
        clearError: true,
      ),
    );

    try {
      final items = await _repository.getRecommendations(
        prompt: trimmed,
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          status: NutriAiStatus.success,
          recommendations: items,
        ),
      );
    } catch (_) {
      if (isClosed) return;

      debugPrint(
        '[NutriAI] loadRecommendations failed',
      );

      emit(
        state.copyWith(
          status: NutriAiStatus.failure,
          errorMessage:
          'Could not load recommendations. Try again.',
        ),
      );
    }
  }

  // ==============================
  // Swap Recommendation
  // ==============================

  void swapRecommendation(String recipeId) {
    if (isClosed) return;

    final list = List<RecipeEntity>.from(
      state.recommendations,
    );

    final index = list.indexWhere(
          (recipe) => recipe.id == recipeId,
    );

    if (index < 0 || list.length < 2) {
      return;
    }

    list.add(list.removeAt(index));

    emit(
      state.copyWith(
        recommendations: list,
      ),
    );
  }

  // ==============================
  // Add Recommendation to Plan
  // ==============================

  Future<MealEntity?> addRecommendationToMealPlan(
      RecipeEntity recipe,
      ) async {
    if (isClosed ||
        state.addingRecipeId != null) {
      return null;
    }

    emit(
      state.copyWith(
        addingRecipeId: recipe.id,
      ),
    );

    try {
      final meal =
      await _updateMealUseCase.addRecipeToMealPlan(
        recipe,
      );

      if (isClosed) return null;

      emit(
        state.copyWith(
          clearAdding: true,
        ),
      );

      return meal;
    } catch (_) {
      if (isClosed) return null;

      debugPrint(
        '[NutriAI] addRecommendationToMealPlan failed',
      );

      emit(
        state.copyWith(
          clearAdding: true,
        ),
      );

      return null;
    }
  }

  // ==============================
  // Swap Planned Meal
  // ==============================

  Future<PlannedMeal?> swapNextMeal() async {
    final plan = state.plan;

    if (isClosed ||
        plan == null ||
        plan.days.isEmpty ||
        state.swappingMeal ||
        state.savingPlan ||
        state.isLoading) {
      return null;
    }

    final day = plan.days.first;

    if (day.meals.isEmpty) return null;

    final index = _swapCursor % day.meals.length;
    final target = day.meals[index];

    emit(
      state.copyWith(
        swappingMeal: true,
      ),
    );

    try {
      final replacement = await _repository.swapMeal(
        planId: plan.id,
        mealType: target.type,
        currentFoodNames: [
          for (final food in target.foods)
            food.name,
        ],
      );

      if (isClosed) return null;

      final meals = List<PlannedMeal>.from(
        day.meals,
      )..[index] = replacement;

      final days = List<PlannedDay>.from(
        plan.days,
      )..[0] = PlannedDay(
        dayNumber: day.dayNumber,
        meals: meals,
      );

      _swapCursor++;

      emit(
        state.copyWith(
          plan: MealPlanEntity(
            id: plan.id,
            title: plan.title,
            days: days,
            createdAt: plan.createdAt,
          ),
          clearSwapping: true,
          planSaved: false,
        ),
      );

      return replacement;
    } catch (_) {
      if (isClosed) return null;

      debugPrint('[NutriAI] swapNextMeal failed');

      emit(
        state.copyWith(
          clearSwapping: true,
        ),
      );

      return null;
    }
  }

  // ==============================
  // Save Meal Plan
  // ==============================

  Future<int> savePlan() async {
    final plan = state.plan;

    if (isClosed ||
        plan == null ||
        plan.days.isEmpty ||
        state.savingPlan ||
        state.planSaved ||
        state.swappingMeal ||
        state.isLoading) {
      return 0;
    }

    emit(
      state.copyWith(
        savingPlan: true,
      ),
    );

    try {
      final saved = await _mealPlanRepository.savePlan(
        plan,
      );

      if (isClosed) return saved;

      emit(
        state.copyWith(
          clearSaving: true,
          planSaved: saved > 0,
        ),
      );

      return saved;
    } catch (_) {
      if (isClosed) return 0;

      debugPrint('[NutriAI] savePlan failed');

      emit(
        state.copyWith(
          clearSaving: true,
        ),
      );

      return 0;
    }
  }
}
