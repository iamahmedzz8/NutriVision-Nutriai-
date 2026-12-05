
import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/usda_remote_datasource.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/open_food_facts_remote_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';

class FoodRepositoryImpl implements FoodRepository {
  final FoodMockDataSource mockDataSource;
  final UsdaRemoteDataSource? usdaRemoteDataSource;

  final OpenFoodFactsRemoteDataSource?
  openFoodFactsRemoteDataSource;

  const FoodRepositoryImpl({
    required this.mockDataSource,
    this.usdaRemoteDataSource,
    this.openFoodFactsRemoteDataSource,
  });

  @override
  List<String> getPopularCategories() {
    return FoodMockDataSource.popularCategories;
  }

  @override
  Future<FoodItemEntity?> getFoodById(String id) async {
    // USDA foods.
    if (id.startsWith('usda_')) {
      return usdaRemoteDataSource?.getFoodById(id);
    }

    // Open Food Facts products.
    if (id.startsWith('off_')) {
      final barcode = id.substring(4);

      return getFoodByBarcode(barcode);
    }

    // Existing mock foods.
    return mockDataSource.getFoodById(id);
  }

  @override
  Future<FoodItemEntity?> getFoodByBarcode(
      String barcode,
      ) async {
    final normalizedBarcode = barcode.trim();

    final remote = openFoodFactsRemoteDataSource;

    if (remote == null) {
      throw StateError(
        'Barcode lookup is not configured.',
      );
    }

    return remote.getProductByBarcode(
      normalizedBarcode,
    );
  }

  @override
  Future<List<FoodItemEntity>> searchFoods({
    String query = '',
    String? category,
    FoodSortBy sortBy = FoodSortBy.calories,
  }) async {
    final trimmedQuery = query.trim();

    final normalizedCategory =
    category?.trim().toLowerCase();

    final hasCategory =
        normalizedCategory != null &&
            normalizedCategory.isNotEmpty;

    final remote = usdaRemoteDataSource;

    // Preserve mock data for automated tests
    // and the initial featured foods screen.
    if (remote == null ||
        (trimmedQuery.isEmpty && !hasCategory)) {
      return _searchMockFoods(
        query: trimmedQuery,
        category: category,
        sortBy: sortBy,
      );
    }

    final effectiveQuery = trimmedQuery.isNotEmpty
        ? trimmedQuery
        : category!.trim();

    final remoteFoods = await remote.searchFoods(
      query: effectiveQuery,
    );

    final filtered = remoteFoods.where((food) {
      return !hasCategory ||
          food.category.toLowerCase() ==
              normalizedCategory;
    }).toList();

    return _sortFoods(
      filtered,
      sortBy,
    );
  }

  Future<List<FoodItemEntity>> _searchMockFoods({
    required String query,
    required String? category,
    required FoodSortBy sortBy,
  }) async {
    final allFoods = await mockDataSource.getAllFoods();

    final normalizedQuery =
    query.trim().toLowerCase();

    final normalizedCategory =
    category?.trim().toLowerCase();

    final filtered = allFoods.where((food) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
              food.name.toLowerCase().contains(
                normalizedQuery,
              ) ||
              food.category.toLowerCase().contains(
                normalizedQuery,
              ) ||
              food.preparation.toLowerCase().contains(
                normalizedQuery,
              );

      final matchesCategory =
          normalizedCategory == null ||
              normalizedCategory.isEmpty ||
              food.category.toLowerCase() ==
                  normalizedCategory;

      return matchesQuery && matchesCategory;
    }).toList();

    return _sortFoods(
      filtered,
      sortBy,
    );
  }

  List<FoodItemEntity> _sortFoods(
      List<FoodItemEntity> foods,
      FoodSortBy sortBy,
      ) {
    final sorted = List<FoodItemEntity>.from(foods);

    sorted.sort((a, b) {
      switch (sortBy) {
        case FoodSortBy.calories:
          return b.defaultCalories.compareTo(
            a.defaultCalories,
          );

        case FoodSortBy.protein:
          return b.defaultProtein.compareTo(
            a.defaultProtein,
          );

        case FoodSortBy.carbs:
          return b.defaultCarbs.compareTo(
            a.defaultCarbs,
          );

        case FoodSortBy.fat:
          return b.defaultFat.compareTo(
            a.defaultFat,
          );
      }
    });

    return sorted;
  }
}
