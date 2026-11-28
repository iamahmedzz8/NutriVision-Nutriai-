import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  final FavoritesRepository repository;

  const GetFavoritesUseCase(this.repository);

  Future<List<FavoriteItemEntity>> call() => repository.getFavorites();

  Stream<List<FavoriteItemEntity>> watch() => repository.watchFavorites();
}
