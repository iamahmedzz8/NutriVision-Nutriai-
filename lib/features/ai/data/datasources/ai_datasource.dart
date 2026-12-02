import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

/// The contract every AI backend implements: the demo datasource for offline
/// work, and AiFirebaseDataSource for the real Gemini calls.
abstract class AiDataSource {
  Future<MealPlanEntity> generateMealPlan({required String prompt});

  Future<String> sendMessage({required String message});

  Future<List<RecipeEntity>> getRecommendations({required String prompt});

  Future<PlannedMeal> swapMeal({
    required String planId,
    required String mealType,
    required List<String> currentFoodNames,
  });
}
