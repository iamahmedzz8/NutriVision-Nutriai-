import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nutrivision/features/food_analysis/data/models/food_item_model.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class MealFoodItemModel extends MealFoodItemEntity {
  const MealFoodItemModel({
    required super.food,
    required super.servingGrams,
  });

  factory MealFoodItemModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return MealFoodItemModel(
      food: FoodItemModel.fromJson(
        Map<String, dynamic>.from(json['food'] as Map),
      ),
      servingGrams: (json['servingGrams'] as num).toDouble(),
    );
  }

  factory MealFoodItemModel.fromEntity(
      MealFoodItemEntity entity,
      ) {
    return MealFoodItemModel(
      food: entity.food,
      servingGrams: entity.servingGrams,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food': FoodItemModel.fromEntity(food).toJson(),
      'servingGrams': servingGrams,
    };
  }
}

class MealModel extends MealEntity {
  const MealModel({
    required super.id,
    required super.name,
    required super.mealType,
    required super.timeLabel,
    required super.emoji,
    required super.items,
    super.loggedAt,
    super.createdAt,
    super.updatedAt,
  });

  factory MealModel.fromJson(
      Map<String, dynamic> json, {
        String? documentId,
      }) {
    return MealModel(
      id: documentId ?? json['id'] as String,
      name: json['name'] as String,
      mealType: json['mealType'] as String,
      timeLabel: json['timeLabel'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '',
      items: (json['items'] as List<dynamic>)
          .map(
            (item) => MealFoodItemModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList(),
      loggedAt: _parseDate(json['loggedAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  factory MealModel.fromEntity(MealEntity entity) {
    return MealModel(
      id: entity.id,
      name: entity.name,
      mealType: entity.mealType,
      timeLabel: entity.timeLabel,
      emoji: entity.emoji,
      items: entity.items,
      loggedAt: entity.loggedAt,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory MealModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    if (data == null) {
      throw StateError('Meal document does not exist.');
    }

    return MealModel.fromJson(
      data,
      documentId: document.id,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mealType': mealType,
      'timeLabel': timeLabel,
      'emoji': emoji,
      'items': items
          .map(
            (item) => MealFoodItemModel.fromEntity(item).toJson(),
      )
          .toList(),
      'loggedAt': loggedAt?.toUtc().toIso8601String(),
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore({
    required bool isNew,
  }) {
    if (loggedAt == null) {
      throw StateError('A meal must have a valid loggedAt date.');
    }

    return {
      'schemaVersion': 1,
      'name': name,
      'mealType': mealType,
      'timeLabel': timeLabel,
      'emoji': emoji,
      'items': items
          .map(
            (item) => MealFoodItemModel.fromEntity(item).toJson(),
      )
          .toList(),
      'loggedAt': Timestamp.fromDate(loggedAt!.toUtc()),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is Timestamp) {
      return value.toDate().toUtc();
    }

    if (value is DateTime) {
      return value.toUtc();
    }

    if (value is String) {
      return DateTime.parse(value).toUtc();
    }

    throw const FormatException('Invalid meal date format.');
  }
}
