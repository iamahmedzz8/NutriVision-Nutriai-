import 'package:nutrivision/features/ai/data/datasources/ai_datasource.dart';
import 'package:nutrivision/features/ai/data/models/meal_plan_model.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class AiDemoDataSource implements AiDataSource {
  // Same recipes (and ids) that Recipe Details uses, so "View Recipe" and
  // "Add to Meal Plan" resolve to real recipes. No change to DI needed.
  final RecipeMockDataSource _recipes;

  AiDemoDataSource({RecipeMockDataSource? recipes})
      : _recipes = recipes ?? RecipeMockDataSource();

  static const List<String> _mealTypes = ['breakfast', 'lunch'];

  // Two real variants per slot type. generateMealPlan uses variant 0 on day 1
  // and variant 1 on day 2, so "Swap Meal" always has an honest alternative.
  static const Map<String, List<List<Map<String, dynamic>>>> _mealPool = {
    'breakfast': [
      [
        {
          'name': 'Oats',
          'grams': 60.0,
          'calories': 228,
          'proteinGrams': 8.0,
          'carbsGrams': 39.0,
          'fatGrams': 4.0,
        },
        {
          'name': 'Banana',
          'grams': 100.0,
          'calories': 89,
          'proteinGrams': 1.1,
          'carbsGrams': 23.0,
          'fatGrams': 0.3,
        },
      ],
      [
        {
          'name': 'Greek yogurt',
          'grams': 170.0,
          'calories': 100,
          'proteinGrams': 17.0,
          'carbsGrams': 6.0,
          'fatGrams': 0.7,
        },
        {
          'name': 'Blueberries',
          'grams': 80.0,
          'calories': 46,
          'proteinGrams': 0.6,
          'carbsGrams': 11.6,
          'fatGrams': 0.3,
        },
      ],
    ],
    'lunch': [
      [
        {
          'name': 'Grilled chicken breast',
          'grams': 150.0,
          'calories': 248,
          'proteinGrams': 46.0,
          'carbsGrams': 0.0,
          'fatGrams': 5.4,
        },
        {
          'name': 'White rice',
          'grams': 120.0,
          'calories': 156,
          'proteinGrams': 3.2,
          'carbsGrams': 34.0,
          'fatGrams': 0.3,
        },
      ],
      [
        {
          'name': 'Tuna',
          'grams': 120.0,
          'calories': 132,
          'proteinGrams': 29.0,
          'carbsGrams': 0.0,
          'fatGrams': 1.0,
        },
        {
          'name': 'Baked sweet potato',
          'grams': 150.0,
          'calories': 135,
          'proteinGrams': 2.4,
          'carbsGrams': 31.5,
          'fatGrams': 0.2,
        },
      ],
    ],
  };

  static List<Map<String, dynamic>> _variant(String type, int index) {
    final variants = _mealPool[type]!;
    return variants[index % variants.length];
  }

  static PlannedFood _food(Map<String, dynamic> json) {
    return PlannedFood(
      name: json['name'] as String,
      grams: (json['grams'] as num).toDouble(),
      calories: (json['calories'] as num).toInt(),
      proteinGrams: (json['proteinGrams'] as num).toDouble(),
      carbsGrams: (json['carbsGrams'] as num).toDouble(),
      fatGrams: (json['fatGrams'] as num).toDouble(),
    );
  }

  Future<MealPlanEntity> generateMealPlan({required String prompt}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    return MealPlanModel.fromJson({
      'id': 'demo_plan_1',
      'title': 'Demo plan',
      'createdAt': DateTime.now().toIso8601String(),
      'days': [
        for (var day = 0; day < 2; day++)
          {
            'dayNumber': day + 1,
            'meals': [
              for (final type in _mealTypes)
                {
                  'type': type,
                  'foods': _variant(type, day),
                },
            ],
          },
      ],
    });
  }

  /// Returns a different meal for one slot. Throws when the demo pool has no
  /// alternative, instead of pretending a re-label is a new meal.
  Future<PlannedMeal> swapMeal({
    required String planId,
    required String mealType,
    required List<String> currentFoodNames,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final type = mealType.toLowerCase();
    final variants = _mealPool[type];
    if (variants == null || variants.length < 2) {
      throw StateError('No alternative meal for $mealType in the demo plan.');
    }

    final current = currentFoodNames.join('|');
    for (final candidate in variants) {
      final names = candidate
          .map((food) => food['name'] as String)
          .join('|');
      if (names != current) {
        return PlannedMeal(
          type: mealType,
          foods: [for (final food in candidate) _food(food)],
        );
      }
    }

    throw StateError('No alternative meal for $mealType in the demo plan.');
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
