import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/food_analysis/data/models/usda_food_model.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

void main() {
  final searchJson = <String, dynamic>{
    'fdcId': 123456,
    'description': 'Chicken breast, grilled',
    'foodNutrients': [
      {
        'nutrientId': 1008,
        'unitName': 'KCAL',
        'value': 165,
      },
      {
        'nutrientId': 1003,
        'unitName': 'G',
        'value': 31,
      },
      {
        'nutrientId': 1005,
        'unitName': 'G',
        'value': 0,
      },
      {
        'nutrientId': 1004,
        'unitName': 'G',
        'value': 3.5,
      },
    ],
  };

  group('UsdaFoodModel', () {
    test('maps USDA search response correctly', () {
      final food = UsdaFoodModel.fromJson(searchJson);

      expect(food.id, 'usda_123456');
      expect(food.externalId, '123456');
      expect(food.source, FoodSource.usda);
      expect(food.name, 'Chicken breast, grilled');
      expect(food.category, 'Chicken');
      expect(food.preparation, 'Grilled');
      expect(food.caloriesPer100g, 165);
      expect(food.proteinPer100g, 31);
      expect(food.carbsPer100g, 0);
      expect(food.fatPer100g, 3.5);
      expect(food.defaultServingGrams, 100);
    });

    test('maps USDA details response correctly', () {
      final food = UsdaFoodModel.fromJson({
        'fdcId': 789123,
        'description': 'Banana, raw',
        'foodNutrients': [
          {
            'nutrient': {
              'id': 1008,
              'unitName': 'kcal',
            },
            'amount': 89,
          },
          {
            'nutrient': {
              'id': 1003,
              'unitName': 'g',
            },
            'amount': 1.1,
          },
          {
            'nutrient': {
              'id': 1005,
              'unitName': 'g',
            },
            'amount': 22.8,
          },
          {
            'nutrient': {
              'id': 1004,
              'unitName': 'g',
            },
            'amount': 0.3,
          },
          {
            'nutrient': {
              'id': 1079,
              'unitName': 'g',
            },
            'amount': 2.6,
          },
          {
            'nutrient': {
              'id': 2000,
              'unitName': 'g',
            },
            'amount': 12.2,
          },
        ],
      });

      expect(food.id, 'usda_789123');
      expect(food.category, 'Fruits');
      expect(food.preparation, 'Raw');
      expect(food.caloriesPer100g, 89);
      expect(food.proteinPer100g, 1.1);
      expect(food.carbsPer100g, 22.8);
      expect(food.fatPer100g, 0.3);
      expect(food.fiberPer100g, 2.6);
      expect(food.sugarPer100g, 12.2);
    });

    test('calculates nutrition for custom serving size', () {
      final food = UsdaFoodModel.fromJson(searchJson);

      expect(food.caloriesForGrams(200), 330);
      expect(food.proteinForGrams(200), 62);
      expect(food.fatForGrams(200), 7);
      expect(food.caloriesForGrams(50), 83);
    });

    test('rejects missing food id', () {
      final json = Map<String, dynamic>.from(searchJson)
        ..remove('fdcId');

      expect(
            () => UsdaFoodModel.fromJson(json),
        throwsFormatException,
      );
    });

    test('rejects missing food description', () {
      final json = Map<String, dynamic>.from(searchJson)
        ..remove('description');

      expect(
            () => UsdaFoodModel.fromJson(json),
        throwsFormatException,
      );
    });

    test('rejects incomplete nutrition data', () {
      expect(
            () => UsdaFoodModel.fromJson({
          'fdcId': 123456,
          'description': 'Chicken',
          'foodNutrients': [],
        }),
        throwsFormatException,
      );
    });

    test('supports alternative energy nutrient ids', () {
      final food = UsdaFoodModel.fromJson({
        ...searchJson,
        'foodNutrients': [
          {
            'nutrientId': 2048,
            'unitName': 'kcal',
            'value': 165,
          },
          {
            'nutrientId': 1003,
            'unitName': 'g',
            'value': 31,
          },
          {
            'nutrientId': 1005,
            'unitName': 'g',
            'value': 0,
          },
          {
            'nutrientId': 1004,
            'unitName': 'g',
            'value': 3.5,
          },
        ],
      });

      expect(food.caloriesPer100g, 165);
    });

    test('preserves USDA source during serialization', () {
      final food = UsdaFoodModel.fromJson(searchJson);
      final json = food.toJson();

      expect(json['source'], 'usda');
      expect(json['externalId'], '123456');
      expect(json['id'], 'usda_123456');
      expect(json['caloriesPer100g'], 165);
    });
  });
}
