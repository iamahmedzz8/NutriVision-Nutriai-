
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:nutrivision/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:nutrivision/features/favorites/presentation/cubit/favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final GetFavoritesUseCase getFavoritesUseCase;
  final FavoritesRepository favoritesRepository;

  StreamSubscription<List<FavoriteItemEntity>>?
  _favoritesSub;

  int _requestId = 0;

  FavoritesCubit({
    required this.getFavoritesUseCase,
    required this.favoritesRepository,
    FavoriteType initialTab = FavoriteType.food,
  }) : super(
    FavoritesState(selectedTab: initialTab),
  );

  bool _isCurrentRequest(int requestId) {
    return !isClosed && requestId == _requestId;
  }

  Future<void> loadFavorites() async {
    if (isClosed) return;

    final requestId = ++_requestId;

    emit(
      state.copyWith(
        isLoading: true,
        allFavorites: const <FavoriteItemEntity>[],
        clearError: true,
      ),
    );

    try {
      await _favoritesSub?.cancel();

      if (!_isCurrentRequest(requestId)) return;

      bool receivedStreamUpdate = false;

      _favoritesSub =
          getFavoritesUseCase.watch().listen(
                (updatedItems) {
              if (!_isCurrentRequest(requestId)) return;

              receivedStreamUpdate = true;

              emit(
                state.copyWith(
                  isLoading: false,
                  allFavorites: updatedItems,
                  clearError: true,
                ),
              );
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!_isCurrentRequest(requestId)) return;

              receivedStreamUpdate = true;

              emit(
                state.copyWith(
                  isLoading: false,
                  allFavorites:
                  const <FavoriteItemEntity>[],
                  errorMessage:
                  'Failed to load favorites.',
                ),
              );
            },
          );

      final items = await getFavoritesUseCase();

      if (!_isCurrentRequest(requestId) ||
          receivedStreamUpdate) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          allFavorites: items,
          clearError: true,
        ),
      );
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          isLoading: false,
          allFavorites: const <FavoriteItemEntity>[],
          errorMessage: 'Failed to load favorites.',
        ),
      );
    }
  }

  void selectTab(FavoriteType tab) {
    if (isClosed) return;

    emit(state.copyWith(selectedTab: tab));
  }

  Future<void> removeFavorite(
      FavoriteItemEntity item,
      ) async {
    if (isClosed) return;

    final requestId = _requestId;
    emit(state.copyWith(clearError: true));

    try {
      await favoritesRepository.removeFavorite(
        id: item.id,
        type: item.type,
      );
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          errorMessage:
          'Failed to remove favorite.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _requestId++;

    await _favoritesSub?.cancel();

    _favoritesSub = null;

    return super.close();
  }
}
