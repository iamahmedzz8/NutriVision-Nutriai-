import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/search_foods_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/search_food_state.dart';

class SearchFoodCubit extends Cubit<SearchFoodState> {
  final SearchFoodsUseCase searchFoodsUseCase;
  final FoodRepository foodRepository;

  final Duration debounceDuration;

  bool _hasCustomSort = false;
  int _requestId = 0;

  SearchFoodCubit({
    required this.searchFoodsUseCase,
    required this.foodRepository,
    this.debounceDuration =
    const Duration(milliseconds: 450),
  }) : super(const SearchFoodState());

  Future<void> loadInitial() async {
    if (isClosed) return;

    await _loadFoods(
      nextState: state,
      errorMessage: 'Failed to load foods. Please try again.',
    );
  }

  Future<void> updateQuery(String query) async {
    if (isClosed) return;

    await _loadFoods(
      nextState: state.copyWith(
        query: query,
      ),
      errorMessage: 'Unable to search foods right now.',
      delay: query.trim().isEmpty
          ? Duration.zero
          : debounceDuration,
    );
  }

  Future<void> toggleCategory(String category) async {
    if (isClosed) return;

    final isSame =
        state.selectedCategory == category;

    final nextCategory =
    isSame ? null : category;

    await _loadFoods(
      nextState: state.copyWith(
        selectedCategory: nextCategory,
        clearCategory: isSame,
      ),
      errorMessage: 'Unable to filter by category.',
    );
  }

  Future<void> selectSort(FoodSortBy sortBy) async {
    if (isClosed) return;

    _hasCustomSort = true;

    await _loadFoods(
      nextState: state.copyWith(
        sortBy: sortBy,
      ),
      errorMessage: 'Unable to sort foods.',
    );
  }

  Future<void> clearFilters() async {
    if (isClosed) return;

    _hasCustomSort = false;

    await _loadFoods(
      nextState: state.copyWith(
        query: '',
        clearCategory: true,
        sortBy: FoodSortBy.calories,
      ),
      errorMessage: 'Failed to load foods. Please try again.',
    );
  }

  Future<void> _loadFoods({
    required SearchFoodState nextState,
    required String errorMessage,
    Duration delay = Duration.zero,
  }) async {
    if (isClosed) return;

    final currentRequestId = ++_requestId;

    final hasCustomSort = _hasCustomSort;

    emit(
      nextState.copyWith(
        isLoading: true,
        clearError: true,
        results: const [],
      ),
    );

    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    if (!_isCurrentRequest(currentRequestId)) {
      return;
    }

    try {
      final categories =
      foodRepository.getPopularCategories();

      emit(
        state.copyWith(
          categories: categories,
        ),
      );

      final foods = await _fetchFoods(
        query: nextState.query,
        category: nextState.selectedCategory,
        sortBy: nextState.sortBy,
        hasCustomSort: hasCustomSort,
      );

      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          results: foods,
          clearError: true,
        ),
      );
    } catch (_) {
      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: errorMessage,
        ),
      );
    }
  }

  bool _isCurrentRequest(int requestId) {
    return !isClosed && requestId == _requestId;
  }

  Future<List<FoodItemEntity>> _fetchFoods({
    required String query,
    required String? category,
    required FoodSortBy sortBy,
    required bool hasCustomSort,
  }) async {
    final results = await searchFoodsUseCase(
      query: query,
      category: category,
      sortBy: sortBy,
    );

    if (!hasCustomSort &&
        query.trim().isEmpty &&
        category == null) {
      const featuredOrder = [
        'food_chicken_breast',
        'food_boiled_egg',
        'food_tuna_water',
      ];

      final ordered = <FoodItemEntity>[];

      for (final id in featuredOrder) {
        ordered.addAll(
          results.where(
                (food) => food.id == id,
          ),
        );
      }

      ordered.addAll(
        results.where(
              (food) => !featuredOrder.contains(food.id),
        ),
      );

      return ordered;
    }

    return results;
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
