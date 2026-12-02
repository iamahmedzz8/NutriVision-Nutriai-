
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';

class MealPlanModel {
  static MealPlanEntity fromJson(Map<String, dynamic> json) {
    final days = (json['days'] as List<dynamic>? ?? const [])
        .map((d) => _dayFromJson(d as Map<String, dynamic>))
        .toList();

    return MealPlanEntity(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      days: days,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static Map<String, dynamic> toJson(MealPlanEntity plan) => {
        'id': plan.id,
        'title': plan.title,
        'createdAt': plan.createdAt.toIso8601String(),
        'days': plan.days
            .map((day) => {
                  'dayNumber': day.dayNumber,
                  'meals': day.meals
                      .map((meal) => {
                            'type': meal.type,
                            'foods': meal.foods
                                .map((food) => {
                                      'name': food.name,
                                      'grams': food.grams,
                                      'calories': food.calories,
                                      'proteinGrams': food.proteinGrams,
                                      'carbsGrams': food.carbsGrams,
                                      'fatGrams': food.fatGrams,
                                    })
                                .toList(),
                          })
                      .toList(),
                })
            .toList(),
      };

  static PlannedDay _dayFromJson(Map<String, dynamic> json) {
    final meals = (json['meals'] as List<dynamic>? ?? const [])
        .map((m) => _mealFromJson(m as Map<String, dynamic>))
        .toList();

    return PlannedDay(
      dayNumber: _toInt(json['dayNumber']),
      meals: meals,
    );
  }

  static PlannedMeal _mealFromJson(Map<String, dynamic> json) {
    final foods = (json['foods'] as List<dynamic>? ?? const [])
        .map((f) => _foodFromJson(f as Map<String, dynamic>))
        .toList();

    return PlannedMeal(
      type: json['type'] as String? ?? '',
      foods: foods,
    );
  }

  static PlannedFood _foodFromJson(Map<String, dynamic> json) => PlannedFood(
        name: json['name'] as String? ?? '',
        grams: _toDouble(json['grams']),
        calories: _toInt(json['calories']),
        proteinGrams: _toDouble(json['proteinGrams']),
        carbsGrams: _toDouble(json['carbsGrams']),
        fatGrams: _toDouble(json['fatGrams']),
      );

  static int _toInt(dynamic value) {
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
