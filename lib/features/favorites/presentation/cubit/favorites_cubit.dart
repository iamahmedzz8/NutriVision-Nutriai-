import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:nutrivision/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:nutrivision/features/favorites/presentation/cubit/favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final GetFavoritesUseCase getFavoritesUseCase;
  final FavoritesRepository favoritesRepository;

  StreamSubscription<List<FavoriteItemEntity>>? _favoritesSub;

  FavoritesCubit({
    required this.getFavoritesUseCase,
    required this.favoritesRepository,
    FavoriteType initialTab = FavoriteType.food,
  }) : super(FavoritesState(selectedTab: initialTab));

  Future<void> loadFavorites() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final items = await getFavoritesUseCase();
      _favoritesSub?.cancel();
      _favoritesSub = getFavoritesUseCase.watch().listen((updatedItems) {
        if (!isClosed) {
          emit(state.copyWith(allFavorites: updatedItems));
        }
      });
      emit(state.copyWith(isLoading: false, allFavorites: items));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load favorites.',
        ),
      );
    }
  }

  void selectTab(FavoriteType tab) {
    emit(state.copyWith(selectedTab: tab));
  }

  Future<void> removeFavorite(FavoriteItemEntity item) async {
    await favoritesRepository.removeFavorite(id: item.id, type: item.type);
  }

  @override
  Future<void> close() async {
    await _favoritesSub?.cancel();
    return super.close();
  }
}
