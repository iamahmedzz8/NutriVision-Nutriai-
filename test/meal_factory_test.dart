
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/models/meal.dart';

FoodItemEntity createFood({
  required String name,
  String? imageUrl,
  double calories = 100,
  double protein = 10,
  double carbs = 20,
  double fat = 5,
  ServingUnit servingUnit = ServingUnit.grams,
}) {
  return FoodItemEntity(
    id: name,
    name: name,
    preparation: '',
    emoji: '🍽️',
    category: 'Other',
    servingLabel: '100',
    servingUnit: servingUnit,
    defaultServingGrams: 100,
    caloriesPer100g: calories,
    proteinPer100g: protein,
    carbsPer100g: carbs,
    fatPer100g: fat,
    imageUrl: imageUrl,
    source: FoodSource.manual,
  );
}

MealFoodItemEntity createItem(
    FoodItemEntity food, {
      double amount = 100,
    }) {
  return MealFoodItemEntity(
    food: food,
    servingGrams: amount,
  );
}

MealEntity createEntity(
    List<MealFoodItemEntity> items,
    ) {
  return MealEntity(
    id: 'test-meal-id',
    name: 'Lunch',
    mealType: 'Lunch',
    timeLabel: '12:02 PM',
    emoji: '🍎',
    items: items,
    loggedAt: DateTime.utc(2026, 12, 7),
  );
}

void main() {
  group('Meal.fromEntity', () {
    test('preserves meal identity and metadata', () {
      final entity = createEntity([
        createItem(
          createFood(name: 'Apple'),
        ),
      ]);

      final meal = Meal.fromEntity(entity);

      expect(meal.id, entity.id);
      expect(meal.name, entity.name);
      expect(meal.type, entity.mealType);
      expect(meal.time, entity.timeLabel);
      expect(meal.icon, entity.emoji);
    });

    test('normalizes common uppercase food names', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: 'APPLE'),
          ),
          createItem(
            createFood(name: 'BANANA'),
          ),
          createItem(
            createFood(name: 'TUNA IN WATER'),
          ),
        ]),
      );

      expect(
        meal.foodNames,
        ['Apple', 'Banana', 'Tuna in Water'],
      );

      expect(meal.primaryFoodName, 'Apple');
      expect(meal.additionalFoodCount, 2);
      expect(meal.itemCount, 3);
    });

    test('removes duplicate display names', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: 'APPLE'),
          ),
          createItem(
            createFood(name: 'Apple'),
          ),
          createItem(
            createFood(name: 'apple'),
          ),
        ]),
      );

      expect(meal.foodNames, ['Apple']);

      // Original food item count is preserved.
      expect(meal.itemCount, 3);
      expect(meal.additionalFoodCount, 0);
    });

    test('normalizes unnecessary whitespace', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(
              name: '  CHICKEN   BREAST  ',
            ),
          ),
        ]),
      );

      expect(
        meal.primaryFoodName,
        'Chicken Breast',
      );
    });

    test('preserves unfamiliar brand names', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(
              name: 'ExampleBrand PRO',
            ),
          ),
        ]),
      );

      expect(
        meal.primaryFoodName,
        'ExampleBrand PRO',
      );
    });

    test('ignores blank food names', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: '   '),
          ),
          createItem(
            createFood(name: 'Apple'),
          ),
        ]),
      );

      expect(meal.foodNames, ['Apple']);
      expect(meal.itemCount, 2);
    });

    test('prefers valid remote image over local image', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: 'Apple'),
          ),
          createItem(
            createFood(
              name: 'Banana',
              imageUrl:
              'https://example.com/banana.jpg',
            ),
          ),
        ]),
      );

      expect(
        meal.imageUrl,
        'https://example.com/banana.jpg',
      );

      expect(
        meal.assetPath,
        'assets/images/foods/banana.webp',
      );

      expect(meal.displayEmoji, '🍌');
    });

    test('uses available local food image', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(
              name: 'Unknown Product',
            ),
          ),
          createItem(
            createFood(name: 'Banana'),
          ),
        ]),
      );

      expect(
        meal.assetPath,
        'assets/images/foods/banana.webp',
      );

      expect(meal.displayEmoji, '🍌');
    });

    test('invalid remote URL does not override valid image', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(
              name: 'Apple',
              imageUrl:
              'http://example.com/apple.jpg',
            ),
          ),
          createItem(
            createFood(
              name: 'Banana',
              imageUrl:
              'https://example.com/banana.jpg',
            ),
          ),
        ]),
      );

      expect(
        meal.imageUrl,
        'https://example.com/banana.jpg',
      );
    });

    test('unknown food uses neutral emoji fallback', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: 'Unknown Product'),
          ),
        ]),
      );

      expect(meal.imageUrl, isNull);
      expect(meal.assetPath, isNull);
      expect(meal.displayEmoji, '🍽️');
    });

    test('empty meal retains legacy presentation', () {
      final meal = Meal.fromEntity(
        createEntity([]),
      );

      expect(meal.hasFoodItems, isFalse);
      expect(meal.foodNames, isEmpty);
      expect(meal.itemCount, 0);
      expect(meal.displayName, 'Lunch');

      expect(meal.kcal, 0);
      expect(meal.protein, 0);
      expect(meal.carbs, 0);
      expect(meal.fat, 0);
    });

    test('preserves exact nutrition totals', () {
      final entity = createEntity([
        createItem(
          createFood(
            name: 'Apple',
            calories: 52,
            protein: 0.3,
            carbs: 13.8,
            fat: 0.2,
          ),
          amount: 150,
        ),
        createItem(
          createFood(
            name: 'Chicken Breast',
            calories: 165,
            protein: 31,
            carbs: 0,
            fat: 3.6,
          ),
          amount: 200,
        ),
      ]);

      final meal = Meal.fromEntity(entity);

      expect(meal.kcal, 408);
      expect(meal.protein, closeTo(62.45, 0.001));
      expect(meal.carbs, closeTo(20.7, 0.001));
      expect(meal.fat, closeTo(7.5, 0.001));

      expect(meal.kcal, entity.totalCalories);
      expect(
        meal.protein,
        entity.exactTotalProtein,
      );
    });

    test('preserves nutrition totals for liquid foods', () {
      final entity = createEntity([
        createItem(
          createFood(
            name: 'Milk',
            servingUnit: ServingUnit.milliliters,
            calories: 60,
            protein: 3.2,
            carbs: 4.8,
            fat: 3.5,
          ),
          amount: 250,
        ),
      ]);

      final meal = Meal.fromEntity(entity);

      expect(meal.kcal, 150);
      expect(meal.protein, closeTo(8, 0.001));
      expect(meal.carbs, closeTo(12, 0.001));
      expect(meal.fat, closeTo(8.75, 0.001));

      expect(entity.totalServingMl, 250);
      expect(entity.totalServingGrams, 0);
    });

    test('generated food names cannot be mutated', () {
      final meal = Meal.fromEntity(
        createEntity([
          createItem(
            createFood(name: 'Apple'),
          ),
        ]),
      );

      expect(
            () => meal.foodNames.add('Banana'),
        throwsUnsupportedError,
      );
    });
  });
}
