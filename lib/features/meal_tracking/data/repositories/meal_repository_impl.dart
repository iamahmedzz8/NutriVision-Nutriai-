import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class MealRepositoryImpl implements MealRepository {
  final MealMockDataSource mockDataSource;

  /// null => demo mode (mock). Non-null => live Firestore.
  final MealFirestoreDataSource? remote;

  const MealRepositoryImpl({required this.mockDataSource, this.remote});

  @override
  Future<MealEntity> addFoodToMeal({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) {
    final r = remote;
    return r != null
        ? r.addFoodToMeal(mealId: mealId, food: food, servingGrams: servingGrams)
        : mockDataSource.addFoodToMeal(
        mealId: mealId, food: food, servingGrams: servingGrams);
  }

  // Owned by Hisham: a plan is NOT a consumed meal -> stays on mock.
  @override
  Future<MealEntity> addRecipeToMealPlan(RecipeEntity recipe) =>
      mockDataSource.addRecipeToMealPlan(recipe);

  @override
  Future<MealEntity> addPlannedMeal({
    required String id,
    required String name,
    required String mealType,
    required String emoji,
    required List<MealFoodItemEntity> items,
  }) =>
      mockDataSource.addPlannedMeal(
          id: id, name: name, mealType: mealType, emoji: emoji, items: items);

  @override
  Future<MealEntity?> getMealById(String mealId) =>
      remote?.getMealById(mealId) ?? mockDataSource.getMealById(mealId);

  @override
  Future<List<MealEntity>> getMeals() =>
      remote?.getMeals() ?? mockDataSource.getMeals();

  @override
  Future<MealEntity> removeFoodFromMeal({
    required String mealId,
    required String foodId,
  }) =>
      remote?.removeFoodFromMeal(mealId: mealId, foodId: foodId) ??
          mockDataSource.removeFoodFromMeal(mealId: mealId, foodId: foodId);

  @override
  Future<MealEntity> scaleMealServings({
    required String mealId,
    required double multiplier,
  }) =>
      remote?.scaleMealServings(mealId: mealId, multiplier: multiplier) ??
          mockDataSource.scaleMealServings(mealId: mealId, multiplier: multiplier);

  @override
  Future<MealEntity> updateMealInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) =>
      remote?.updateMealInfo(
          mealId: mealId, name: name, mealType: mealType, timeLabel: timeLabel) ??
          mockDataSource.updateMealInfo(
              mealId: mealId, name: name, mealType: mealType, timeLabel: timeLabel);

  @override
  Stream<MealEntity> watchMeal(String mealId) =>
      remote?.watchMeal(mealId) ?? mockDataSource.watchMeal(mealId);

  @override
  Future<MealEntity> createMeal(MealEntity meal) =>
      remote?.createMeal(meal) ?? mockDataSource.createMeal(meal);

  @override
  Future<void> deleteMeal(String mealId) =>
      remote?.deleteMeal(mealId) ?? mockDataSource.deleteMeal(mealId);

  @override
  Future<List<MealEntity>> getMealsByDateRange(
      DateTime startUtc, DateTime endUtc) =>
      remote?.getMealsByDateRange(startUtc, endUtc) ??
          mockDataSource.getMealsByDateRange(startUtc, endUtc);

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc, DateTime endUtc) =>
      remote?.watchMealsByDateRange(startUtc, endUtc) ??
          mockDataSource.watchMealsByDateRange(startUtc, endUtc);
}