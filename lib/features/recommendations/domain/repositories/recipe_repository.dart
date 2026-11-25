import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

abstract class RecipeRepository {
  Future<RecipeEntity?> getRecipeById(String id);

  Future<List<RecipeEntity>> getRecipes();
}
