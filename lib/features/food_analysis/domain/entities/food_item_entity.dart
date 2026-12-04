
enum FoodSortBy { calories, protein, carbs, fat }

enum FoodSource {
  mock,
  usda,
  openFoodFacts,
  manual,
}

class FoodItemEntity {
  final String id;
  final String name;
  final String preparation;
  final String emoji;
  final String category;
  final String servingLabel;
  final double defaultServingGrams;
  final double detailServingGrams;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;

  final FoodSource source;
  final String? externalId;
  final String? imageUrl;
  final String? barcode;

  const FoodItemEntity({
    required this.id,
    required this.name,
    required this.preparation,
    required this.emoji,
    required this.category,
    required this.servingLabel,
    required this.defaultServingGrams,
    double? detailServingGrams,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g = 0,
    this.sugarPer100g = 0,
    this.source = FoodSource.mock,
    this.externalId,
    this.imageUrl,
    this.barcode,
  }) : detailServingGrams =
      detailServingGrams ?? defaultServingGrams;

  double exactCaloriesForGrams(double grams) =>
      (caloriesPer100g * grams) / 100;

  double exactProteinForGrams(double grams) =>
      (proteinPer100g * grams) / 100;

  double exactCarbsForGrams(double grams) =>
      (carbsPer100g * grams) / 100;

  double exactFatForGrams(double grams) =>
      (fatPer100g * grams) / 100;

  int caloriesForGrams(double grams) =>
      exactCaloriesForGrams(grams).round();

  int proteinForGrams(double grams) =>
      exactProteinForGrams(grams).round();

  int carbsForGrams(double grams) =>
      exactCarbsForGrams(grams).round();

  int fatForGrams(double grams) =>
      exactFatForGrams(grams).round();

  int fiberForGrams(double grams) =>
      ((fiberPer100g * grams) / 100).round();

  int sugarForGrams(double grams) =>
      ((sugarPer100g * grams) / 100).round();

  int get defaultCalories =>
      caloriesForGrams(defaultServingGrams);

  int get defaultProtein =>
      proteinForGrams(defaultServingGrams);

  int get defaultCarbs =>
      carbsForGrams(defaultServingGrams);

  int get defaultFat =>
      fatForGrams(defaultServingGrams);
}
