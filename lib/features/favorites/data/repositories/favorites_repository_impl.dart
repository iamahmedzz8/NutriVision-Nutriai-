import 'package:nutrivision/features/favorites/data/datasources/favorites_local_datasource.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource localDataSource;

  const FavoritesRepositoryImpl({required this.localDataSource});

  @override
  Future<List<FavoriteItemEntity>> getFavorites() {
    return localDataSource.getFavorites();
  }

  @override
  Future<bool> isFavorite({required String id, required FavoriteType type}) {
    return localDataSource.isFavorite(id: id, type: type);
  }

  @override
  Future<void> removeFavorite({
    required String id,
    required FavoriteType type,
  }) {
    return localDataSource.removeFavorite(id: id, type: type);
  }

  @override
  Future<bool> toggleFavorite(FavoriteItemEntity item) {
    return localDataSource.toggleFavorite(item);
  }

  @override
  Stream<List<FavoriteItemEntity>> watchFavorites() {
    return localDataSource.watchFavorites();
  }
}
