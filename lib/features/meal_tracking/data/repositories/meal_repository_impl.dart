import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class MealRepositoryImpl implements MealRepository {
  final MealMockDataSource mockDataSource;

  const MealRepositoryImpl({required this.mockDataSource});

  @override
  Future<MealEntity> addFoodToMeal({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) {
    return mockDataSource.addFoodToMeal(
      mealId: mealId,
      food: food,
      servingGrams: servingGrams,
    );
  }

  @override
  Future<MealEntity> addRecipeToMealPlan(RecipeEntity recipe) {
    return mockDataSource.addRecipeToMealPlan(recipe);
  }

  @override
  Future<MealEntity> addPlannedMeal({
    required String id,
    required String name,
    required String mealType,
    required String emoji,
    required List<MealFoodItemEntity> items,
  }) {
    return mockDataSource.addPlannedMeal(
      id: id,
      name: name,
      mealType: mealType,
      emoji: emoji,
      items: items,
    );
  }

  @override
  Future<MealEntity?> getMealById(String mealId) {
    return mockDataSource.getMealById(mealId);
  }

  @override
  Future<List<MealEntity>> getMeals() {
    return mockDataSource.getMeals();
  }

  @override
  Future<MealEntity> removeFoodFromMeal({
    required String mealId,
    required String foodId,
  }) {
    return mockDataSource.removeFoodFromMeal(mealId: mealId, foodId: foodId);
  }

  @override
  Future<MealEntity> scaleMealServings({
    required String mealId,
    required double multiplier,
  }) {
    return mockDataSource.scaleMealServings(
      mealId: mealId,
      multiplier: multiplier,
    );
  }

  @override
  Future<MealEntity> updateMealInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) {
    return mockDataSource.updateMealInfo(
      mealId: mealId,
      name: name,
      mealType: mealType,
      timeLabel: timeLabel,
    );
  }

  @override
  Stream<MealEntity> watchMeal(String mealId) {
    return mockDataSource.watchMeal(mealId);
  }

  @override
  Future<MealEntity> createMeal(MealEntity meal) {
    return mockDataSource.createMeal(meal);
  }

  @override
  Future<void> deleteMeal(String mealId) {
    return mockDataSource.deleteMeal(mealId);
  }

  @override
  Future<List<MealEntity>> getMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      ) {
    return mockDataSource.getMealsByDateRange(startUtc, endUtc);
  }

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      ) {
    return mockDataSource.watchMealsByDateRange(startUtc, endUtc);
  }
}