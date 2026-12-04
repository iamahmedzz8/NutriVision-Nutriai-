import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';

class UserGoalsModel extends UserGoalsEntity {
  const UserGoalsModel({
    required super.dailyCalories,
    required super.dailyProteinGrams,
    required super.dailyCarbsGrams,
    required super.dailyFatGrams,
    required super.dailyWaterMl,
    required super.targetWeightKg,
    required super.goalType,
    super.updatedAt,
  });

  factory UserGoalsModel.fromJson(Map<String, dynamic> json) {
    return UserGoalsModel(
      dailyCalories: (json['dailyCalories'] as num?)?.toInt() ?? 0,
      dailyProteinGrams: (json['dailyProteinGrams'] as num?)?.toInt() ?? 0,
      dailyCarbsGrams: (json['dailyCarbsGrams'] as num?)?.toInt() ?? 0,
      dailyFatGrams: (json['dailyFatGrams'] as num?)?.toInt() ?? 0,
      dailyWaterMl: (json['dailyWaterMl'] as num?)?.toInt() ?? 0,
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 0,
      goalType: json['goalType'] as String? ?? '',
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  factory UserGoalsModel.fromEntity(UserGoalsEntity entity) {
    return UserGoalsModel(
      dailyCalories: entity.dailyCalories,
      dailyProteinGrams: entity.dailyProteinGrams,
      dailyCarbsGrams: entity.dailyCarbsGrams,
      dailyFatGrams: entity.dailyFatGrams,
      dailyWaterMl: entity.dailyWaterMl,
      targetWeightKg: entity.targetWeightKg,
      goalType: entity.goalType,
      updatedAt: entity.updatedAt,
    );
  }

  factory UserGoalsModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError('Goals document does not exist.');
    }

    return UserGoalsModel.fromJson(data);
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyCalories': dailyCalories,
      'dailyProteinGrams': dailyProteinGrams,
      'dailyCarbsGrams': dailyCarbsGrams,
      'dailyFatGrams': dailyFatGrams,
      'dailyWaterMl': dailyWaterMl,
      'targetWeightKg': targetWeightKg,
      'goalType': goalType,
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'dailyCalories': dailyCalories,
      'dailyProteinGrams': dailyProteinGrams,
      'dailyCarbsGrams': dailyCarbsGrams,
      'dailyFatGrams': dailyFatGrams,
      'dailyWaterMl': dailyWaterMl,
      'targetWeightKg': targetWeightKg,
      'goalType': goalType,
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

    throw const FormatException('Invalid goals date format.');
  }
}