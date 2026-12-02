import 'package:nutrivision/features/ai/data/models/meal_plan_model.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class AiDemoDataSource {
  // Same recipes (and ids) that Recipe Details uses, so "View Recipe" and
  // "Add to Meal Plan" resolve to real recipes. No change to DI needed.
  final RecipeMockDataSource _recipes;

  AiDemoDataSource({RecipeMockDataSource? recipes})
      : _recipes = recipes ?? RecipeMockDataSource();

  Future<MealPlanEntity> generateMealPlan({required String prompt}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    return MealPlanModel.fromJson({
      'id': 'demo_plan_1',
      'title': 'Demo plan',
      'createdAt': DateTime.now().toIso8601String(),
      'days': [
        {
          'dayNumber': 1,
          'meals': [
            {
              'type': 'breakfast',
              'foods': [
                {
                  'name': 'Oats',
                  'grams': 60,
                  'calories': 228,
                  'proteinGrams': 8.0,
                  'carbsGrams': 39.0,
                  'fatGrams': 4.0,
                },
                {
                  'name': 'Banana',
                  'grams': 100,
                  'calories': 89,
                  'proteinGrams': 1.1,
                  'carbsGrams': 23.0,
                  'fatGrams': 0.3,
                },
              ],
            },
            {
              'type': 'lunch',
              'foods': [
                {
                  'name': 'Grilled chicken breast',
                  'grams': 150,
                  'calories': 248,
                  'proteinGrams': 46.0,
                  'carbsGrams': 0.0,
                  'fatGrams': 5.4,
                },
                {
                  'name': 'White rice',
                  'grams': 120,
                  'calories': 156,
                  'proteinGrams': 3.2,
                  'carbsGrams': 34.0,
                  'fatGrams': 0.3,
                },
              ],
            },
          ],
        },
        {
          'dayNumber': 2,
          'meals': [
            {
              'type': 'breakfast',
              'foods': [
                {
                  'name': 'Greek yogurt',
                  'grams': 170,
                  'calories': 100,
                  'proteinGrams': 17.0,
                  'carbsGrams': 6.0,
                  'fatGrams': 0.7,
                },
              ],
            },
            {
              'type': 'lunch',
              'foods': [
                {
                  'name': 'Tuna',
                  'grams': 120,
                  'calories': 132,
                  'proteinGrams': 29.0,
                  'carbsGrams': 0.0,
                  'fatGrams': 1.0,
                },
              ],
            },
          ],
        },
      ],
    });
  }

  Future<String> sendMessage({required String message}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    return 'This is a demo reply. A real AI answer is not connected yet. '
        'You asked: $message';
  }

  Future<List<RecipeEntity>> getRecommendations({
    required String prompt,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    return List<RecipeEntity>.from(await _recipes.getRecipes());
  }
}
