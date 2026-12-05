
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/food_analysis/data/models/food_item_model.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/models/meal_model.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

void main() {
  const solidFood = FoodItemEntity(
    id: 'test_chicken',
    name: 'Chicken Breast',
    preparation: 'Grilled',
    emoji: '🍗',
    category: 'Chicken',
    servingLabel: '100g serving',
    servingUnit: ServingUnit.grams,
    defaultServingGrams: 100,
    caloriesPer100g: 165,
    proteinPer100g: 31,
    carbsPer100g: 0,
    fatPer100g: 3.6,
  );

  const liquidFood = FoodItemEntity(
    id: 'test_juice',
    name: 'Orange Juice',
    preparation: '',
    emoji: '🧃',
    category: 'Drinks',
    servingLabel: '100 ml serving',
    servingUnit: ServingUnit.milliliters,
    defaultServingGrams: 100,
    caloriesPer100g: 45,
    proteinPer100g: 0.7,
    carbsPer100g: 10.4,
    fatPer100g: 0.2,
  );

  const mixedMeal = MealEntity(
    id: 'test_mixed_meal',
    name: 'Mixed Meal',
    mealType: 'Lunch',
    timeLabel: '1:00 PM',
    emoji: '🍽',
    items: [
      MealFoodItemEntity(
        food: solidFood,
        servingGrams: 200,
      ),
      MealFoodItemEntity(
        food: liquidFood,
        servingGrams: 250,
      ),
    ],
  );

  group('Serving Unit Serialization', () {
    test('preserves liquid unit after JSON round trip', () {
      final model = FoodItemModel.fromEntity(liquidFood);

      final restored = FoodItemModel.fromJson(
        model.toJson(),
      );

      expect(restored.isLiquid, isTrue);
      expect(
        restored.servingUnit,
        ServingUnit.milliliters,
      );
      expect(restored.servingUnitSymbol, 'ml');
      expect(restored.defaultServingAmount, 100);
      expect(restored.caloriesPer100g, 45);
    });

    test('preserves solid unit after JSON round trip', () {
      final model = FoodItemModel.fromEntity(solidFood);

      final restored = FoodItemModel.fromJson(
        model.toJson(),
      );

      expect(restored.isLiquid, isFalse);
      expect(restored.servingUnit, ServingUnit.grams);
      expect(restored.servingUnitSymbol, 'g');
    });

    test('legacy food defaults to grams', () {
      final json = FoodItemModel.fromEntity(
        solidFood,
      ).toJson();

      json.remove('servingUnit');

      final restored = FoodItemModel.fromJson(json);

      expect(restored.servingUnit, ServingUnit.grams);
      expect(restored.isLiquid, isFalse);
    });

    test('rejects unknown serving units', () {
      final json = FoodItemModel.fromEntity(
        solidFood,
      ).toJson();

      json['servingUnit'] = 'unknown';

      expect(
            () => FoodItemModel.fromJson(json),
        throwsFormatException,
      );
    });
  });

  group('Mixed Meal Nutrition', () {
    test('separates mass from volume', () {
      expect(mixedMeal.totalServingGrams, 200);
      expect(mixedMeal.totalServingMl, 250);
      expect(mixedMeal.hasSolids, isTrue);
      expect(mixedMeal.hasLiquids, isTrue);
    });

    test('calculates mixed meal nutrition correctly', () {
      expect(mixedMeal.totalCalories, 443);
      expect(mixedMeal.totalProtein, 64);
      expect(mixedMeal.totalCarbs, 26);
      expect(mixedMeal.totalFat, 8);
    });

    test('preserves units and nutrition after meal JSON round trip', () {
      final model = MealModel.fromEntity(mixedMeal);

      final restored = MealModel.fromJson(
        model.toJson(),
      );

      expect(restored.items.length, 2);
      expect(restored.items.first.isLiquid, isFalse);
      expect(restored.items.last.isLiquid, isTrue);

      expect(restored.totalServingGrams, 200);
      expect(restored.totalServingMl, 250);

      expect(
        restored.totalCalories,
        mixedMeal.totalCalories,
      );

      expect(
        restored.totalProtein,
        mixedMeal.totalProtein,
      );

      expect(
        restored.totalCarbs,
        mixedMeal.totalCarbs,
      );

      expect(
        restored.totalFat,
        mixedMeal.totalFat,
      );
    });
  });

  group('Meal Serving Operations', () {
    late MealMockDataSource dataSource;

    setUp(() {
      dataSource = MealMockDataSource(
        foodDataSource: FoodMockDataSource(),
      );
    });

    test('merges matching liquid portions', () async {
      const mealId = MealMockDataSource.defaultMealId;

      await dataSource.addFoodToMeal(
        mealId: mealId,
        food: liquidFood,
        servingGrams: 250,
      );

      final meal = await dataSource.addFoodToMeal(
        mealId: mealId,
        food: liquidFood,
        servingGrams: 250,
      );

      final items = meal.items.where(
            (item) => item.food.id == liquidFood.id,
      );

      expect(items.length, 1);
      expect(items.single.servingAmount, 500);
      expect(items.single.volumeMl, 500);
      expect(items.single.weightGrams, 0);
    });

    test('rejects merging incompatible units', () async {
      const mealId = MealMockDataSource.defaultMealId;

      const incompatibleFood = FoodItemEntity(
        id: 'test_juice',
        name: 'Orange Juice',
        preparation: '',
        emoji: '🧃',
        category: 'Drinks',
        servingLabel: '100g serving',
        servingUnit: ServingUnit.grams,
        defaultServingGrams: 100,
        caloriesPer100g: 45,
        proteinPer100g: 0.7,
        carbsPer100g: 10.4,
        fatPer100g: 0.2,
      );

      await dataSource.addFoodToMeal(
        mealId: mealId,
        food: liquidFood,
        servingGrams: 250,
      );

      await expectLater(
        dataSource.addFoodToMeal(
          mealId: mealId,
          food: incompatibleFood,
          servingGrams: 100,
        ),
        throwsStateError,
      );

      final meal = await dataSource.getMealById(mealId);

      expect(meal!.totalServingMl, 250);
    });

    test('scales liquid portions without changing units', () async {
      const mealId = MealMockDataSource.defaultMealId;

      await dataSource.addFoodToMeal(
        mealId: mealId,
        food: liquidFood,
        servingGrams: 250,
      );

      final meal = await dataSource.scaleMealServings(
        mealId: mealId,
        multiplier: 2,
      );

      final item = meal.items.firstWhere(
            (item) => item.food.id == liquidFood.id,
      );

      expect(item.isLiquid, isTrue);
      expect(item.servingAmount, 500);
      expect(item.volumeMl, 500);
      expect(item.weightGrams, 0);
      expect(item.calories, 225);
    });
  });
}
