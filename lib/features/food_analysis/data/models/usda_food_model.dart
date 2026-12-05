import 'package:nutrivision/features/food_analysis/data/models/food_item_model.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/core/services/food_image_service.dart';
class UsdaFoodModel extends FoodItemModel {
  const UsdaFoodModel({
    required super.id,
    required super.name,
    required super.preparation,
    required super.emoji,
    required super.category,
    required super.servingLabel,
    required super.defaultServingGrams,
    super.detailServingGrams,
    required super.caloriesPer100g,
    required super.proteinPer100g,
    required super.carbsPer100g,
    required super.fatPer100g,
    super.fiberPer100g,
    super.sugarPer100g,
    super.externalId,
    super.barcode,
  }) : super(source: FoodSource.usda);

  factory UsdaFoodModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final fdcId = json['fdcId']?.toString();
    final name = json['description']?.toString().trim();

    if (fdcId == null ||
        fdcId.isEmpty ||
        name == null ||
        name.isEmpty) {
      throw const FormatException('Invalid USDA food data.');
    }

    final rawNutrients = json['foodNutrients'];

    final nutrients = rawNutrients is List
        ? rawNutrients
        : const [];

    final calories = _findNutrient(
      nutrients,
      [1008, 2048, 2047],
      'kcal',
    );

    final protein = _findNutrient(
      nutrients,
      [1003],
      'g',
    );

    final carbs = _findNutrient(
      nutrients,
      [1005],
      'g',
    );

    final fat = _findNutrient(
      nutrients,
      [1004],
      'g',
    );

    if (calories == null ||
        protein == null ||
        carbs == null ||
        fat == null) {
      throw const FormatException(
        'Incomplete USDA nutrition data.',
      );
    }

    final category = FoodImageService.categoryFor(name);

    return UsdaFoodModel(
      id: 'usda_$fdcId',
      externalId: fdcId,
      name: name,
      preparation: _detectPreparation(name),
      emoji: FoodImageService.emojiFor(name),
      category: category,
      servingLabel: '100g serving',
      defaultServingGrams: 100,
      detailServingGrams: 100,
      caloriesPer100g: calories,
      proteinPer100g: protein,
      carbsPer100g: carbs,
      fatPer100g: fat,
      fiberPer100g: _findNutrient(
        nutrients,
        [1079],
        'g',
      ) ?? 0,
      sugarPer100g: _findNutrient(
        nutrients,
        [2000, 1063],
        'g',
      ) ?? 0,
      barcode: json['gtinUpc']?.toString(),
    );
  }

  static double? _findNutrient(
      List<dynamic> nutrients,
      List<int> ids,
      String expectedUnit,
      ) {
    for (final id in ids) {
      for (final item in nutrients) {
        if (item is! Map) continue;

        final nested = item['nutrient'];

        final nutrientId = nested is Map
            ? nested['id']
            : item['nutrientId'];

        final unit = nested is Map
            ? nested['unitName']
            : item['unitName'];

        if (int.tryParse('$nutrientId') != id) {
          continue;
        }

        if (unit?.toString().toLowerCase() !=
            expectedUnit.toLowerCase()) {
          continue;
        }

        final rawValue = item['amount'] ?? item['value'];

        final value = rawValue is num
            ? rawValue.toDouble()
            : double.tryParse('$rawValue');

        if (value != null &&
            value.isFinite &&
            value >= 0) {
          return value;
        }
      }
    }

    return null;
  }



  static String _detectPreparation(String name) {
    final text = name.toLowerCase();

    if (text.contains('grilled')) return 'Grilled';
    if (text.contains('boiled')) return 'Boiled';
    if (text.contains('steamed')) return 'Steamed';
    if (text.contains('roasted')) return 'Roasted';
    if (text.contains('baked')) return 'Baked';
    if (text.contains('fried')) return 'Fried';
    if (text.contains('cooked')) return 'Cooked';
    if (text.contains('raw')) return 'Raw';
    if (text.contains('fresh')) return 'Fresh';

    return '';
  }


}
