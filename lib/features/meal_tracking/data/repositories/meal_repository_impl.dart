
import 'package:nutrivision/features/ai/data/datasources/meal_plan_remote_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class MealRepositoryImpl
    implements MealRepository, MealSessionGuard {
  final MealMockDataSource mockDataSource;

  /// null => Mock Mode.
  /// Non-null => Live Firestore.
  final MealFirestoreDataSource? remote;

  final MealPlanRemoteDataSource? plannedRecipesRemote;

  const MealRepositoryImpl({
    required this.mockDataSource,
    this.remote,
    this.plannedRecipesRemote,
  });

  // ==============================
  // Session Protection
  // ==============================

  @override
  String? captureSession() {
    return remote?.currentUid;
  }

  @override
  void ensureSession(String? expectedUid) {
    final dataSource = remote;

    if (dataSource == null) return;

    if (expectedUid == null) {
      throw StateError(
        'Invalid authentication session.',
      );
    }

    dataSource.ensureSession(expectedUid);
  }

  // ==============================
  // Add Food
  // ==============================

  @override
  Future<MealEntity> addFoodToMeal({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) {
    final r = remote;

    return r != null
        ? r.addFoodToMeal(
      mealId: mealId,
      food: food,
      servingGrams: servingGrams,
    )
        : mockDataSource.addFoodToMeal(
      mealId: mealId,
      food: food,
      servingGrams: servingGrams,
    );
  }

  // ==============================
  // Planned Recipes
  // ==============================

  @override
  Future<MealEntity> addRecipeToMealPlan(
      RecipeEntity recipe,
      ) async {
    final dataSource = remote;

    if (dataSource == null) {
      return mockDataSource.addRecipeToMealPlan(
        recipe,
      );
    }

    final plans = plannedRecipesRemote;

    if (plans == null) {
      throw StateError(
        'Planned recipe storage is not configured.',
      );
    }

    final uid = dataSource.currentUid;

    await plans.savePlannedRecipe(
      uid: uid,
      recipe: recipe,
    );

    dataSource.ensureSession(uid);

    // Compatibility result for the existing Cubits.
    // This is not a consumed meal.
    return MealEntity(
      id: 'meal_plan_${recipe.id}',
      name: recipe.title,
      mealType: 'Planned Meal',
      timeLabel: 'Today',
      emoji: recipe.emoji,
      items: const [],
    );
  }

  // ==============================
  // Planned Meals
  // ==============================


  @override
  Future<MealEntity> addPlannedMeal({
    required String id,
    required String name,
    required String mealType,
    required String emoji,
    required List<MealFoodItemEntity> items,
  }) async {
    if (remote != null) {
      throw StateError(
        'Use MealPlanRepository to save plans in live mode.',
      );
    }

    return mockDataSource.addPlannedMeal(
      id: id,
      name: name,
      mealType: mealType,
      emoji: emoji,
      items: items,
    );
  }


  // ==============================
  // Read Meals
  // ==============================

  @override
  Future<MealEntity?> getMealById(String mealId) =>
      remote?.getMealById(mealId) ??
          mockDataSource.getMealById(mealId);

  @override
  Future<List<MealEntity>> getMeals() =>
      remote?.getMeals() ??
          mockDataSource.getMeals();

  @override
  Stream<MealEntity> watchMeal(String mealId) =>
      remote?.watchMeal(mealId) ??
          mockDataSource.watchMeal(mealId);

  // ==============================
  // Remove Food
  // ==============================

  @override
  Future<MealEntity> removeFoodFromMeal({
    required String mealId,
    required String foodId,
  }) =>
      remote?.removeFoodFromMeal(
        mealId: mealId,
        foodId: foodId,
      ) ??
          mockDataSource.removeFoodFromMeal(
            mealId: mealId,
            foodId: foodId,
          );

  // ==============================
  // Scale Servings
  // ==============================

  @override
  Future<MealEntity> scaleMealServings({
    required String mealId,
    required double multiplier,
  }) =>
      remote?.scaleMealServings(
        mealId: mealId,
        multiplier: multiplier,
      ) ??
          mockDataSource.scaleMealServings(
            mealId: mealId,
            multiplier: multiplier,
          );

  // ==============================
  // Update Meal Information
  // ==============================

  @override
  Future<MealEntity> updateMealInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) =>
      remote?.updateMealInfo(
        mealId: mealId,
        name: name,
        mealType: mealType,
        timeLabel: timeLabel,
      ) ??
          mockDataSource.updateMealInfo(
            mealId: mealId,
            name: name,
            mealType: mealType,
            timeLabel: timeLabel,
          );

  // ==============================
  // Create & Delete
  // ==============================

  @override
  Future<MealEntity> createMeal(MealEntity meal) =>
      remote?.createMeal(meal) ??
          mockDataSource.createMeal(meal);

  @override
  Future<void> deleteMeal(String mealId) =>
      remote?.deleteMeal(mealId) ??
          mockDataSource.deleteMeal(mealId);

  // ==============================
  // Date Range Queries
  // ==============================

  @override
  Future<List<MealEntity>> getMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      ) =>
      remote?.getMealsByDateRange(
        startUtc,
        endUtc,
      ) ??
          mockDataSource.getMealsByDateRange(
            startUtc,
            endUtc,
          );

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc,
      DateTime endUtc,
      ) =>
      remote?.watchMealsByDateRange(
        startUtc,
        endUtc,
      ) ??
          mockDataSource.watchMealsByDateRange(
            startUtc,
            endUtc,
          );
}
