class Meal {
  final String? id;
  final String type;
  final String icon;
  final String name;
  final String time;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;

  const Meal({
    this.id,
    required this.type,
    required this.icon,
    required this.name,
    required this.time,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}