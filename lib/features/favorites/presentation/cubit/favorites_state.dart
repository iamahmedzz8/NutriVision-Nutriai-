import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';

class FavoritesState {
  final bool isLoading;
  final String? errorMessage;
  final FavoriteType selectedTab;
  final List<FavoriteItemEntity> allFavorites;

  const FavoritesState({
    this.isLoading = false,
    this.errorMessage,
    this.selectedTab = FavoriteType.food,
    this.allFavorites = const [],
  });

  List<FavoriteItemEntity> get visibleFavorites =>
      allFavorites.where((item) => item.type == selectedTab).toList();

  FavoritesState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    FavoriteType? selectedTab,
    List<FavoriteItemEntity>? allFavorites,
  }) {
    return FavoritesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedTab: selectedTab ?? this.selectedTab,
      allFavorites: allFavorites ?? this.allFavorites,
    );
  }
}
