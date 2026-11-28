class RecipeEntity {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final bool isAiGenerated;
  final double rating;
  final int calories;
  final int proteinGrams;
  final String prepTimeLabel;
  final String difficulty;
  final List<String> ingredients;
  final List<String> steps;

  const RecipeEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.isAiGenerated,
    required this.rating,
    required this.calories,
    required this.proteinGrams,
    required this.prepTimeLabel,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });
}
