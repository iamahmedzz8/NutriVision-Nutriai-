import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

class SearchFoodState {
  final bool isLoading;
  final String? errorMessage;
  final String query;
  final String? selectedCategory;
  final FoodSortBy sortBy;
  final List<String> categories;
  final List<FoodItemEntity> results;

  const SearchFoodState({
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
    this.selectedCategory,
    this.sortBy = FoodSortBy.calories,
    this.categories = const [],
    this.results = const [],
  });

  SearchFoodState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? query,
    String? selectedCategory,
    bool clearCategory = false,
    FoodSortBy? sortBy,
    List<String>? categories,
    List<FoodItemEntity>? results,
  }) {
    return SearchFoodState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: query ?? this.query,
      selectedCategory: clearCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      sortBy: sortBy ?? this.sortBy,
      categories: categories ?? this.categories,
      results: results ?? this.results,
    );
  }
}
