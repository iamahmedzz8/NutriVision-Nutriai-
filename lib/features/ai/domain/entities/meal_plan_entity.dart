class PlannedFood {
  final String name;
  final double grams;
  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;

  const PlannedFood({
    required this.name,
    required this.grams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });
}

class PlannedMeal {
  final String type;
  final List<PlannedFood> foods;

  const PlannedMeal({required this.type, required this.foods});

  int get calories => foods.fold(0, (sum, f) => sum + f.calories);
}

class PlannedDay {
  final int dayNumber;
  final List<PlannedMeal> meals;

  const PlannedDay({required this.dayNumber, required this.meals});

  int get calories => meals.fold(0, (sum, meal) => sum + meal.calories);
}

class MealPlanEntity {
  final String id;
  final String title;
  final List<PlannedDay> days;
  final DateTime createdAt;

  const MealPlanEntity({
    required this.id,
    required this.title,
    required this.days,
    required this.createdAt,
  });
}
