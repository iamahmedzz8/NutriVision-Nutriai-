import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';
import 'package:nutrivision/features/recommendations/domain/repositories/recipe_repository.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeMockDataSource mockDataSource;

  const RecipeRepositoryImpl({required this.mockDataSource});

  @override
  Future<RecipeEntity?> getRecipeById(String id) {
    return mockDataSource.getRecipeById(id);
  }

  @override
  Future<List<RecipeEntity>> getRecipes() {
    return mockDataSource.getRecipes();
  }
}
