import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

class FoodItemModel extends FoodItemEntity {
  const FoodItemModel({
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
    super.source,
    super.externalId,
    super.imageUrl,
    super.barcode,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      preparation: json['preparation'] as String,
      emoji: json['emoji'] as String,
      category: json['category'] as String,
      servingLabel: json['servingLabel'] as String,
      defaultServingGrams:
      (json['defaultServingGrams'] as num).toDouble(),
      detailServingGrams:
      (json['detailServingGrams'] as num?)?.toDouble(),
      caloriesPer100g:
      (json['caloriesPer100g'] as num).toDouble(),
      proteinPer100g:
      (json['proteinPer100g'] as num).toDouble(),
      carbsPer100g:
      (json['carbsPer100g'] as num).toDouble(),
      fatPer100g:
      (json['fatPer100g'] as num).toDouble(),
      fiberPer100g:
      (json['fiberPer100g'] as num?)?.toDouble() ?? 0,
      sugarPer100g:
      (json['sugarPer100g'] as num?)?.toDouble() ?? 0,
      source: _parseSource(json['source']),
      externalId: json['externalId'] as String?,
      imageUrl: json['imageUrl'] as String?,
      barcode: json['barcode'] as String?,
    );
  }

  factory FoodItemModel.fromEntity(FoodItemEntity entity) {
    return FoodItemModel(
      id: entity.id,
      name: entity.name,
      preparation: entity.preparation,
      emoji: entity.emoji,
      category: entity.category,
      servingLabel: entity.servingLabel,
      defaultServingGrams: entity.defaultServingGrams,
      detailServingGrams: entity.detailServingGrams,
      caloriesPer100g: entity.caloriesPer100g,
      proteinPer100g: entity.proteinPer100g,
      carbsPer100g: entity.carbsPer100g,
      fatPer100g: entity.fatPer100g,
      fiberPer100g: entity.fiberPer100g,
      sugarPer100g: entity.sugarPer100g,
      source: entity.source,
      externalId: entity.externalId,
      imageUrl: entity.imageUrl,
      barcode: entity.barcode,
    );
  }

  static FoodSource _parseSource(dynamic value) {
    if (value == null) {
      return FoodSource.mock;
    }

    return FoodSource.values.firstWhere(
          (source) => source.name == value,
      orElse: () => throw FormatException(
        'Unsupported food source: $value',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'preparation': preparation,
      'emoji': emoji,
      'category': category,
      'servingLabel': servingLabel,
      'defaultServingGrams': defaultServingGrams,
      'detailServingGrams': detailServingGrams,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbsPer100g': carbsPer100g,
      'fatPer100g': fatPer100g,
      'fiberPer100g': fiberPer100g,
      'sugarPer100g': sugarPer100g,
      'source': source.name,
      'externalId': externalId,
      'imageUrl': imageUrl,
      'barcode': barcode,
    };
  }
}
