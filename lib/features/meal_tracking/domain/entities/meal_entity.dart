import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

class MealFoodItemEntity {
  final FoodItemEntity food;
  final double servingGrams;

  const MealFoodItemEntity({required this.food, required this.servingGrams});

  int get calories => food.caloriesForGrams(servingGrams);
  int get proteinGrams => food.proteinForGrams(servingGrams);
  int get carbsGrams => food.carbsForGrams(servingGrams);
  int get fatGrams => food.fatForGrams(servingGrams);

  MealFoodItemEntity copyWith({FoodItemEntity? food, double? servingGrams}) {
    return MealFoodItemEntity(
      food: food ?? this.food,
      servingGrams: servingGrams ?? this.servingGrams,
    );
  }
}

class MealEntity {
  final String id;
  final String name;
  final String mealType;
  final String timeLabel;
  final String emoji;
  final List<MealFoodItemEntity> items;

  const MealEntity({
    required this.id,
    required this.name,
    required this.mealType,
    required this.timeLabel,
    required this.emoji,
    required this.items,
  });

  int get totalCalories =>
      items.fold<int>(0, (sum, item) => sum + item.calories);

  int get totalProtein =>
      items.fold<int>(0, (sum, item) => sum + item.proteinGrams);

  int get totalCarbs =>
      items.fold<int>(0, (sum, item) => sum + item.carbsGrams);

  int get totalFat => items.fold<int>(0, (sum, item) => sum + item.fatGrams);

  MealEntity copyWith({
    String? id,
    String? name,
    String? mealType,
    String? timeLabel,
    String? emoji,
    List<MealFoodItemEntity>? items,
  }) {
    return MealEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      mealType: mealType ?? this.mealType,
      timeLabel: timeLabel ?? this.timeLabel,
      emoji: emoji ?? this.emoji,
      items: items ?? this.items,
    );
  }
}
