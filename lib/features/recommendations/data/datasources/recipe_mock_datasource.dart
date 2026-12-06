import 'package:nutrivision/features/recommendations/data/models/recipe_model.dart';

class RecipeMockDataSource {
  static const List<RecipeModel> _recipes = [
    RecipeModel(
      id: 'recipe_lemon_herb_chicken_bowl',
      title: 'Lemon Herb Chicken Bowl',
      description: 'High-protein grilled chicken bowl tossed with zesty lemon, herbs, and steamed rice.',
      emoji: '🍗',
      isAiGenerated: true,
      rating: 4.8,
      calories: 480,
      proteinGrams: 52,
      prepTimeLabel: '20m',
      difficulty: 'Easy',
      ingredients: [
        '200g Chicken breast',
        '150g Cooked rice',
        '1 Lemon, juiced',
      ],
      steps: [
        'Season chicken with lemon and herbs.',
        'Grill 6 min each side.',
        'Serve over rice with salad.',
      ],
    ),
    RecipeModel(
      id: 'recipe_tuna_potato_bowl',
      title: 'Tuna Potato Bowl',
      description: 'Balanced high-protein dinner pairing flaky tuna with roasted sweet potato and greens.',
      emoji: '🐟',
      isAiGenerated: true,
      rating: 4.7,
      calories: 460,
      proteinGrams: 42,
      prepTimeLabel: '25m',
      difficulty: 'Easy',
      ingredients: [
        '150g Tuna in water',
        '150g Baked sweet potato',
        '100g Steamed broccoli',
      ],
      steps: [
        'Roast cubed sweet potato until tender.',
        'Drain tuna and flake with lemon juice.',
        'Assemble bowl with steamed broccoli.',
      ],
    ),
  ];

  final List<RecipeModel> _generated = [];

  void cacheGeneratedRecipes(Iterable<RecipeModel> recipes) {
    for (final recipe in recipes) {
      final index = _generated.indexWhere((r) => r.id == recipe.id);
      if (index >= 0) {
        _generated[index] = recipe;
      } else {
        _generated.add(recipe);
      }
    }
  }

  Future<List<RecipeModel>> getRecipes() async => [..._recipes, ..._generated];

  Future<RecipeModel?> getRecipeById(String id) async {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    for (final recipe in _generated) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }
}
