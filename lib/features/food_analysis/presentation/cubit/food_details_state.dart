import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

class FoodDetailsState {
  final bool isLoading;
  final bool isAddingToMeal;
  final String? errorMessage;
  final FoodItemEntity? food;
  final double servingGrams;
  final bool isFavorite;

  const FoodDetailsState({
    this.isLoading = false,
    this.isAddingToMeal = false,
    this.errorMessage,
    this.food,
    this.servingGrams = 100,
    this.isFavorite = false,
  });

  int get calories => food?.caloriesForGrams(servingGrams) ?? 0;
  int get protein => food?.proteinForGrams(servingGrams) ?? 0;
  int get carbs => food?.carbsForGrams(servingGrams) ?? 0;
  int get fat => food?.fatForGrams(servingGrams) ?? 0;
  int get fiber => food?.fiberForGrams(servingGrams) ?? 0;
  int get sugar => food?.sugarForGrams(servingGrams) ?? 0;

  FoodDetailsState copyWith({
    bool? isLoading,
    bool? isAddingToMeal,
    String? errorMessage,
    bool clearError = false,
    FoodItemEntity? food,
    double? servingGrams,
    bool? isFavorite,
  }) {
    return FoodDetailsState(
      isLoading: isLoading ?? this.isLoading,
      isAddingToMeal: isAddingToMeal ?? this.isAddingToMeal,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      food: food ?? this.food,
      servingGrams: servingGrams ?? this.servingGrams,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
