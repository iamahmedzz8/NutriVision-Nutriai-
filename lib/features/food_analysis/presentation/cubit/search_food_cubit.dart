import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/search_foods_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/search_food_state.dart';

class SearchFoodCubit extends Cubit<SearchFoodState> {
  final SearchFoodsUseCase searchFoodsUseCase;
  final FoodRepository foodRepository;
  bool _hasCustomSort = false;

  SearchFoodCubit({
    required this.searchFoodsUseCase,
    required this.foodRepository,
  }) : super(const SearchFoodState());

  Future<void> loadInitial() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final categories = foodRepository.getPopularCategories();
      final foods = await _fetchFoods(
        query: state.query,
        category: state.selectedCategory,
        sortBy: state.sortBy,
      );
      emit(
        state.copyWith(
          isLoading: false,
          categories: categories,
          results: foods,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load foods. Please try again.',
        ),
      );
    }
  }

  Future<void> updateQuery(String query) async {
    emit(state.copyWith(query: query, isLoading: true, clearError: true));
    try {
      final foods = await _fetchFoods(
        query: query,
        category: state.selectedCategory,
        sortBy: state.sortBy,
      );
      emit(state.copyWith(isLoading: false, results: foods));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to search foods right now.',
        ),
      );
    }
  }

  Future<void> toggleCategory(String category) async {
    final isSame = state.selectedCategory == category;
    final nextCategory = isSame ? null : category;
    emit(
      state.copyWith(
        selectedCategory: nextCategory,
        clearCategory: isSame,
        isLoading: true,
        clearError: true,
      ),
    );
    try {
      final foods = await _fetchFoods(
        query: state.query,
        category: nextCategory,
        sortBy: state.sortBy,
      );
      emit(state.copyWith(isLoading: false, results: foods));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to filter by category.',
        ),
      );
    }
  }

  Future<void> selectSort(FoodSortBy sortBy) async {
    _hasCustomSort = true;
    emit(state.copyWith(sortBy: sortBy, isLoading: true, clearError: true));
    try {
      final foods = await _fetchFoods(
        query: state.query,
        category: state.selectedCategory,
        sortBy: sortBy,
      );
      emit(state.copyWith(isLoading: false, results: foods));
    } catch (_) {
      emit(
        state.copyWith(isLoading: false, errorMessage: 'Unable to sort foods.'),
      );
    }
  }

  Future<void> clearFilters() async {
    _hasCustomSort = false;
    emit(
      state.copyWith(
        query: '',
        clearCategory: true,
        sortBy: FoodSortBy.calories,
        isLoading: true,
        clearError: true,
      ),
    );
    await loadInitial();
  }

  Future<List<FoodItemEntity>> _fetchFoods({
    required String query,
    required String? category,
    required FoodSortBy sortBy,
  }) async {
    final results = await searchFoodsUseCase(
      query: query,
      category: category,
      sortBy: sortBy,
    );

    if (!_hasCustomSort && query.trim().isEmpty && category == null) {
      const featuredOrder = [
        'food_chicken_breast',
        'food_boiled_egg',
        'food_tuna_water',
      ];
      final ordered = List<FoodItemEntity>.from(results);
      ordered.sort((a, b) {
        final idxA = featuredOrder.indexOf(a.id);
        final idxB = featuredOrder.indexOf(b.id);
        if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
        if (idxA != -1) return -1;
        if (idxB != -1) return 1;
        return 0;
      });
      return ordered;
    }

    return results;
  }
}
