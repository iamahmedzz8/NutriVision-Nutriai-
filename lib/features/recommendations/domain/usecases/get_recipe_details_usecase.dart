import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';
import 'package:nutrivision/features/recommendations/domain/repositories/recipe_repository.dart';

class GetRecipeDetailsUseCase {
  final RecipeRepository repository;

  const GetRecipeDetailsUseCase(this.repository);

  Future<RecipeEntity?> call(String id) {
    return repository.getRecipeById(id);
  }
}
