
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

enum NutriAiStatus { initial, loading, success, failure }

class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({required this.text, required this.isUser});
}

class NutriAiState {
  final NutriAiStatus status;
  final List<ChatMessage> messages;
  final MealPlanEntity? plan;
  final List<RecipeEntity> recommendations;
  final String? addingRecipeId;
  final bool swappingMeal;
  final bool savingPlan;
  final bool planSaved;
  final String? errorMessage;

  const NutriAiState({
    this.status = NutriAiStatus.initial,
    this.messages = const [],
    this.plan,
    this.recommendations = const [],
    this.addingRecipeId,
    this.swappingMeal = false,
    this.savingPlan = false,
    this.planSaved = false,
    this.errorMessage,
  });

  bool get isLoading => status == NutriAiStatus.loading;

  NutriAiState copyWith({
    NutriAiStatus? status,
    List<ChatMessage>? messages,
    MealPlanEntity? plan,
    List<RecipeEntity>? recommendations,
    String? addingRecipeId,
    bool clearAdding = false,
    bool swappingMeal = false,
    bool clearSwapping = false,
    bool savingPlan = false,
    bool clearSaving = false,
    bool? planSaved,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NutriAiState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      plan: plan ?? this.plan,
      recommendations: recommendations ?? this.recommendations,
      addingRecipeId:
          clearAdding ? null : (addingRecipeId ?? this.addingRecipeId),
      swappingMeal:
          clearSwapping ? false : (swappingMeal || this.swappingMeal),
      savingPlan: clearSaving ? false : (savingPlan || this.savingPlan),
      planSaved: planSaved ?? this.planSaved,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
