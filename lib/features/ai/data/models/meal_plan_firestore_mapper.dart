import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';

class MealPlanFirestoreMapper {
  MealPlanFirestoreMapper._();

  static List<Map<String, dynamic>> daysToFirestore(List<PlannedDay> days) {
    return [
      for (final day in days)
        {
          'dayNumber': day.dayNumber,
          'meals': [
            for (final meal in day.meals)
              {
                'type': meal.type,
                'foods': [
                  for (final food in meal.foods)
                    {
                      'name': food.name,
                      'grams': food.grams,
                      'calories': food.calories,
                      'proteinGrams': food.proteinGrams,
                      'carbsGrams': food.carbsGrams,
                      'fatGrams': food.fatGrams,
                    },
                ],
              },
          ],
        },
    ];
  }

  static List<PlannedDay> daysFromFirestore(Object? value) {
    if (value is! List) return const [];

    final days = <PlannedDay>[];
    for (var i = 0; i < value.length; i++) {
      final day = _map(value[i]);
      final rawMeals = day['meals'] is List ? day['meals'] as List : const [];

      days.add(
        PlannedDay(
          dayNumber: _int(day['dayNumber'], i + 1),
          meals: [for (final meal in rawMeals) _meal(meal)],
        ),
      );
    }

    return days;
  }

  static PlannedMeal _meal(Object? value) {
    final json = _map(value);
    final rawFoods = json['foods'] is List ? json['foods'] as List : const [];

    return PlannedMeal(
      type: _string(json['type'], 'meal'),
      foods: [for (final food in rawFoods) _food(food)],
    );
  }

  static PlannedFood _food(Object? value) {
    final json = _map(value);

    return PlannedFood(
      name: _string(json['name'], 'Food'),
      grams: _double(json['grams'], 100),
      calories: _int(json['calories']),
      proteinGrams: _double(json['proteinGrams']),
      carbsGrams: _double(json['carbsGrams']),
      fatGrams: _double(json['fatGrams']),
    );
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is! Map) return const <String, dynamic>{};

    return {
      for (final entry in value.entries) entry.key.toString(): entry.value,
    };
  }

  static String _string(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static int _int(Object? value, [int fallback = 0]) {
    if (value is num) return value.round();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed.round();
    }
    return fallback;
  }

  static double _double(Object? value, [double fallback = 0]) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
    return fallback;
  }
}
