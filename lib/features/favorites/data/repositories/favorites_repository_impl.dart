
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:nutrivision/features/favorites/data/datasources/favorites_local_datasource.dart';
import 'package:nutrivision/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl
    implements FavoritesRepository {
  final FavoritesLocalDataSource localDataSource;
  final FavoritesRemoteDataSource? remoteDataSource;
  final FirebaseAuth? firebaseAuth;

  const FavoritesRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
    this.firebaseAuth,
  }) : assert(
  (remoteDataSource == null) ==
      (firebaseAuth == null),
  );

  bool get _useRemote => remoteDataSource != null;

  String? get _currentUid =>
      firebaseAuth?.currentUser?.uid;

  String _requireUid() {
    final uid = _currentUid;

    if (uid == null || uid.isEmpty) {
      throw StateError(
        'You must sign in to manage favorites.',
      );
    }

    return uid;
  }

  @override
  Future<List<FavoriteItemEntity>> getFavorites() async {
    if (!_useRemote) {
      return localDataSource.getFavorites();
    }

    final uid = _currentUid;

    if (uid == null) {
      return const <FavoriteItemEntity>[];
    }

    final items = await remoteDataSource!.getFavorites(
      uid: uid,
    );

    if (_currentUid != uid) {
      return const <FavoriteItemEntity>[];
    }

    return items;
  }

  @override
  Future<bool> isFavorite({
    required String id,
    required FavoriteType type,
  }) async {
    if (!_useRemote) {
      return localDataSource.isFavorite(
        id: id,
        type: type,
      );
    }

    final uid = _currentUid;

    if (uid == null) return false;

    final result = await remoteDataSource!.isFavorite(
      uid: uid,
      id: id,
      type: type,
    );

    return _currentUid == uid && result;
  }

  @override
  Future<bool> toggleFavorite(
      FavoriteItemEntity item,
      ) async {
    if (!_useRemote) {
      return localDataSource.toggleFavorite(item);
    }

    final uid = _requireUid();

    final result = await remoteDataSource!.toggleFavorite(
      uid: uid,
      item: item,
    );

    if (_currentUid != uid) {
      throw StateError(
        'Authentication changed during the operation.',
      );
    }

    return result;
  }

  @override
  Future<void> removeFavorite({
    required String id,
    required FavoriteType type,
  }) async {
    if (!_useRemote) {
      return localDataSource.removeFavorite(
        id: id,
        type: type,
      );
    }

    final uid = _requireUid();

    await remoteDataSource!.removeFavorite(
      uid: uid,
      id: id,
      type: type,
    );

    if (_currentUid != uid) {
      throw StateError(
        'Authentication changed during the operation.',
      );
    }
  }

  @override
  Stream<List<FavoriteItemEntity>> watchFavorites() {
    if (!_useRemote) {
      return localDataSource.watchFavorites();
    }

    StreamSubscription<User?>? authSubscription;

    StreamSubscription<List<FavoriteItemEntity>>?
    favoritesSubscription;

    int generation = 0;

    late StreamController<List<FavoriteItemEntity>>
    controller;

    Future<void> handleUser(User? user) async {
      final currentGeneration = ++generation;

      final previousSubscription =
          favoritesSubscription;

      favoritesSubscription = null;

      // Clear previous account data immediately.

      if (!controller.isClosed) {
        controller.add(const <FavoriteItemEntity>[]);
      }

      await previousSubscription?.cancel();

      if (controller.isClosed ||
          currentGeneration != generation ||
          user == null ||
          _currentUid != user.uid) {
        return;
      }

      favoritesSubscription = remoteDataSource!
          .watchFavorites(uid: user.uid)
          .listen(
            (items) {
          if (!controller.isClosed &&
              currentGeneration == generation &&
              _currentUid == user.uid) {
            controller.add(items);
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed &&
              currentGeneration == generation &&
              _currentUid == user.uid) {
            controller.addError(error, stackTrace);
          }
        },
      );
    }

    controller =
        StreamController<List<FavoriteItemEntity>>(
          onListen: () {
            authSubscription =
                firebaseAuth!.authStateChanges().listen(
                      (user) {
                    unawaited(handleUser(user));
                  },
                  onError: (
                      Object error,
                      StackTrace stackTrace,
                      ) {
                    if (!controller.isClosed) {
                      controller.addError(error, stackTrace);
                    }
                  },
                );
          },
          onCancel: () async {
            generation++;

            await authSubscription?.cancel();
            await favoritesSubscription?.cancel();

            authSubscription = null;
            favoritesSubscription = null;
          },
        );

    return controller.stream;
  }
}
