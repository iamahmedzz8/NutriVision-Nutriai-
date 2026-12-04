import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class RecipeDetailsState {
  final bool isLoading;
  final bool isAddingToMealPlan;
  final String? errorMessage;
  final RecipeEntity? recipe;
  final bool isSaved;

  const RecipeDetailsState({
    this.isLoading = false,
    this.isAddingToMealPlan = false,
    this.errorMessage,
    this.recipe,
    this.isSaved = false,
  });

  RecipeDetailsState copyWith({
    bool? isLoading,
    bool? isAddingToMealPlan,
    String? errorMessage,
    bool clearError = false,
    RecipeEntity? recipe,
    bool? isSaved,
  }) {
    return RecipeDetailsState(
      isLoading: isLoading ?? this.isLoading,
      isAddingToMealPlan: isAddingToMealPlan ?? this.isAddingToMealPlan,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      recipe: recipe ?? this.recipe,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
