
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nutrivision/features/favorites/data/models/favorite_item_model.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';

class FavoritesRemoteDataSource {
  final FirebaseFirestore firestore;

  const FavoritesRemoteDataSource({
    required this.firestore,
  });

  // Each user has a separate favorites collection.

  CollectionReference<Map<String, dynamic>> _collection(
      String uid,
      ) {
    if (uid.trim().isEmpty) {
      throw StateError(
        'An authenticated user is required.',
      );
    }

    return firestore
        .collection('users')
        .doc(uid)
        .collection('favorites');
  }

  // Generate a safe and unique document ID
  // using both favorite type and original ID.

  String _documentId({
    required String id,
    required FavoriteType type,
  }) {
    final encodedId = base64Url
        .encode(utf8.encode(id))
        .replaceAll('=', '');

    return '${type.name}_$encodedId';
  }

  DocumentReference<Map<String, dynamic>> _document({
    required String uid,
    required String id,
    required FavoriteType type,
  }) {
    return _collection(uid).doc(
      _documentId(
        id: id,
        type: type,
      ),
    );
  }

  // Read all favorites for the current user.

  Future<List<FavoriteItemEntity>> getFavorites({
    required String uid,
  }) async {
    final snapshot = await _collection(uid)
        .orderBy('createdAt', descending: true)
        .get();

    return _parseSnapshot(snapshot);
  }

  // Listen to real-time favorites updates.

  Stream<List<FavoriteItemEntity>> watchFavorites({
    required String uid,
  }) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_parseSnapshot);
  }

  // Check whether a specific item is saved.

  Future<bool> isFavorite({
    required String uid,
    required String id,
    required FavoriteType type,
  }) async {
    final snapshot = await _document(
      uid: uid,
      id: id,
      type: type,
    ).get();

    return snapshot.exists;
  }

  // Atomically add or remove a favorite.

  Future<bool> toggleFavorite({
    required String uid,
    required FavoriteItemEntity item,
  }) {
    final reference = _document(
      uid: uid,
      id: item.id,
      type: item.type,
    );

    return firestore.runTransaction<bool>(
          (transaction) async {
        final snapshot = await transaction.get(
          reference,
        );

        if (snapshot.exists) {
          transaction.delete(reference);
          return false;
        }

        final model = FavoriteItemModel.fromEntity(
          item,
        );

        transaction.set(reference, {
          ...model.toJson(),
          'schemaVersion': 1,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return true;
      },
    );
  }

  // Remove a specific favorite.

  Future<void> removeFavorite({
    required String uid,
    required String id,
    required FavoriteType type,
  }) {
    return _document(
      uid: uid,
      id: id,
      type: type,
    ).delete();
  }

  // Convert Firestore documents into domain entities.

  List<FavoriteItemEntity> _parseSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    return List<FavoriteItemEntity>.unmodifiable(
      snapshot.docs.map(
            (document) => FavoriteItemModel.fromJson(
          document.data(),
        ),
      ),
    );
  }
}
