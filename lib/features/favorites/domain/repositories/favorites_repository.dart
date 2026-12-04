import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';

abstract class FavoritesRepository {
  Stream<List<FavoriteItemEntity>> watchFavorites();

  Future<List<FavoriteItemEntity>> getFavorites();

  Future<bool> isFavorite({required String id, required FavoriteType type});

  Future<bool> toggleFavorite(FavoriteItemEntity item);

  Future<void> removeFavorite({required String id, required FavoriteType type});
}
