import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class RecipeModel extends RecipeEntity {
  const RecipeModel({
    required super.id,
    required super.title,
    required super.description,
    required super.emoji,
    required super.isAiGenerated,
    required super.rating,
    required super.calories,
    required super.proteinGrams,
    super.carbsGrams,
    super.fatGrams,
    required super.prepTimeLabel,
    required super.difficulty,
    required super.ingredients,
    required super.steps,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      emoji: json['emoji'] as String,
      isAiGenerated: json['isAiGenerated'] as bool,
      rating: (json['rating'] as num).toDouble(),
      calories: json['calories'] as int,
      proteinGrams: json['proteinGrams'] as int,
      carbsGrams: (json['carbsGrams'] as num?)?.round() ?? 0,
      fatGrams: (json['fatGrams'] as num?)?.round() ?? 0,
      prepTimeLabel: json['prepTimeLabel'] as String,
      difficulty: json['difficulty'] as String,
      ingredients: List<String>.from(json['ingredients'] as List<dynamic>),
      steps: List<String>.from(json['steps'] as List<dynamic>),
    );
  }
}
