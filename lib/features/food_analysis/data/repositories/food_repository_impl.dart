import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';

class FoodRepositoryImpl implements FoodRepository {
  final FoodMockDataSource mockDataSource;

  const FoodRepositoryImpl({required this.mockDataSource});

  @override
  List<String> getPopularCategories() => FoodMockDataSource.popularCategories;

  @override
  Future<FoodItemEntity?> getFoodById(String id) {
    return mockDataSource.getFoodById(id);
  }

  @override
  Future<List<FoodItemEntity>> searchFoods({
    String query = '',
    String? category,
    FoodSortBy sortBy = FoodSortBy.calories,
  }) async {
    final allFoods = await mockDataSource.getAllFoods();
    final trimmedQuery = query.trim().toLowerCase();

    final filtered = allFoods.where((food) {
      final matchesQuery =
          trimmedQuery.isEmpty ||
          food.name.toLowerCase().contains(trimmedQuery) ||
          food.category.toLowerCase().contains(trimmedQuery) ||
          food.preparation.toLowerCase().contains(trimmedQuery);

      final matchesCategory =
          category == null ||
          category.isEmpty ||
          food.category.toLowerCase() == category.toLowerCase();

      return matchesQuery && matchesCategory;
    }).toList();

    filtered.sort((a, b) {
      switch (sortBy) {
        case FoodSortBy.calories:
          return b.defaultCalories.compareTo(a.defaultCalories);
        case FoodSortBy.protein:
          return b.defaultProtein.compareTo(a.defaultProtein);
        case FoodSortBy.carbs:
          return b.defaultCarbs.compareTo(a.defaultCarbs);
        case FoodSortBy.fat:
          return b.defaultFat.compareTo(a.defaultFat);
      }
    });

    return filtered;
  }
}
