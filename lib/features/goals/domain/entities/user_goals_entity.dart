class UserGoalsEntity {
  final int dailyCalories;
  final int dailyProteinGrams;
  final int dailyCarbsGrams;
  final int dailyFatGrams;
  final int dailyWaterMl;
  final double targetWeightKg;
  final String goalType;
  final DateTime? updatedAt;

  const UserGoalsEntity({
    required this.dailyCalories,
    required this.dailyProteinGrams,
    required this.dailyCarbsGrams,
    required this.dailyFatGrams,
    required this.dailyWaterMl,
    required this.targetWeightKg,
    required this.goalType,
    this.updatedAt,
  });

  UserGoalsEntity copyWith({
    int? dailyCalories,
    int? dailyProteinGrams,
    int? dailyCarbsGrams,
    int? dailyFatGrams,
    int? dailyWaterMl,
    double? targetWeightKg,
    String? goalType,
    DateTime? updatedAt,
  }) {
    return UserGoalsEntity(
      dailyCalories: dailyCalories ?? this.dailyCalories,
      dailyProteinGrams: dailyProteinGrams ?? this.dailyProteinGrams,
      dailyCarbsGrams: dailyCarbsGrams ?? this.dailyCarbsGrams,
      dailyFatGrams: dailyFatGrams ?? this.dailyFatGrams,
      dailyWaterMl: dailyWaterMl ?? this.dailyWaterMl,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      goalType: goalType ?? this.goalType,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}