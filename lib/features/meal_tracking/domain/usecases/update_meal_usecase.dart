import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class UpdateMealUseCase {
  final MealRepository repository;

  const UpdateMealUseCase(this.repository);

  Future<MealEntity> addFood({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) {
    return repository.addFoodToMeal(
      mealId: mealId,
      food: food,
      servingGrams: servingGrams,
    );
  }

  Future<MealEntity> removeFood({
    required String mealId,
    required String foodId,
  }) {
    return repository.removeFoodFromMeal(mealId: mealId, foodId: foodId);
  }

  Future<MealEntity> updateInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) {
    return repository.updateMealInfo(
      mealId: mealId,
      name: name,
      mealType: mealType,
      timeLabel: timeLabel,
    );
  }

  Future<MealEntity> scaleServings({
    required String mealId,
    required double multiplier,
  }) {
    return repository.scaleMealServings(mealId: mealId, multiplier: multiplier);
  }

  Future<MealEntity> addRecipeToMealPlan(RecipeEntity recipe) {
    return repository.addRecipeToMealPlan(recipe);
  }

  Future<MealEntity> addPlannedMeal({
    required String id,
    required String name,
    required String mealType,
    required String emoji,
    required List<MealFoodItemEntity> items,
  }) {
    return repository.addPlannedMeal(
      id: id,
      name: name,
      mealType: mealType,
      emoji: emoji,
      items: items,
    );
  }
}
