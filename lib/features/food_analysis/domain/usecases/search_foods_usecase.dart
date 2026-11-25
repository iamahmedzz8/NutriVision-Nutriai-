import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';

class SearchFoodsUseCase {
  final FoodRepository repository;

  const SearchFoodsUseCase(this.repository);

  Future<List<FoodItemEntity>> call({
    String query = '',
    String? category,
    FoodSortBy sortBy = FoodSortBy.calories,
  }) {
    return repository.searchFoods(
      query: query,
      category: category,
      sortBy: sortBy,
    );
  }
}
