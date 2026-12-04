import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';

class ToggleFavoriteUseCase {
  final FavoritesRepository repository;

  const ToggleFavoriteUseCase(this.repository);

  Future<bool> call(FavoriteItemEntity item) {
    return repository.toggleFavorite(item);
  }
}
