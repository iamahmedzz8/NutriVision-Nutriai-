import 'dart:async';
import 'dart:convert';

import 'package:nutrivision/features/favorites/data/models/favorite_item_model.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesLocalDataSource {
  static const String _storageKey = 'nutrivision_favorites_v1';

  final SharedPreferences preferences;
  final StreamController<List<FavoriteItemEntity>> _controller =
      StreamController<List<FavoriteItemEntity>>.broadcast();

  List<FavoriteItemModel>? _cache;

  FavoritesLocalDataSource({required this.preferences});

  static const List<FavoriteItemModel> _defaultSeed = [
    FavoriteItemModel(
      id: 'food_chicken_breast',
      type: FavoriteType.food,
      title: 'Chicken Breast',
      subtitle: '165 kcal · 31g protein',
      emoji: '🍗',
      calories: 165,
      proteinGrams: 31,
    ),
    FavoriteItemModel(
      id: 'food_protein_oatmeal',
      type: FavoriteType.food,
      title: 'Protein Oatmeal',
      subtitle: '420 kcal · 32g protein',
      emoji: '🥣',
      calories: 420,
      proteinGrams: 32,
    ),
    FavoriteItemModel(
      id: 'food_tuna_water',
      type: FavoriteType.food,
      title: 'Tuna in Water',
      subtitle: '116 kcal · 26g protein',
      emoji: '🐟',
      calories: 116,
      proteinGrams: 26,
    ),
    FavoriteItemModel(
      id: 'food_boiled_egg',
      type: FavoriteType.food,
      title: 'Boiled Egg',
      subtitle: '78 kcal · 6g protein',
      emoji: '🍳',
      calories: 78,
      proteinGrams: 6,
    ),
    FavoriteItemModel(
      id: 'meal_grilled_chicken_bowl',
      type: FavoriteType.meal,
      title: 'Grilled Chicken Bowl',
      subtitle: '570 kcal · 68g protein',
      emoji: '🍗',
      calories: 570,
      proteinGrams: 68,
    ),
  ];

  List<FavoriteItemModel> _loadOrSeed() {
    if (_cache != null) return List<FavoriteItemModel>.from(_cache!);

    final raw = preferences.getString(_storageKey);
    if (raw == null) {
      _cache = List<FavoriteItemModel>.from(_defaultSeed);
      unawaited(_persist(_cache!));
      return List<FavoriteItemModel>.from(_cache!);
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _cache = decoded
          .map(
            (item) => FavoriteItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      _cache = List<FavoriteItemModel>.from(_defaultSeed);
    }

    return List<FavoriteItemModel>.from(_cache!);
  }

  Future<void> _persist(List<FavoriteItemModel> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await preferences.setString(_storageKey, encoded);
  }

  Stream<List<FavoriteItemEntity>> watchFavorites() {
    return _controller.stream;
  }

  Future<List<FavoriteItemEntity>> getFavorites() async {
    return _loadOrSeed();
  }

  Future<bool> isFavorite({
    required String id,
    required FavoriteType type,
  }) async {
    final items = _loadOrSeed();
    return items.any((item) => item.id == id && item.type == type);
  }

  Future<bool> toggleFavorite(FavoriteItemEntity item) async {
    final items = _loadOrSeed();
    final existingIndex = items.indexWhere(
      (element) => element.id == item.id && element.type == item.type,
    );

    late final bool isNowFavorite;
    if (existingIndex >= 0) {
      items.removeAt(existingIndex);
      isNowFavorite = false;
    } else {
      items.insert(0, FavoriteItemModel.fromEntity(item));
      isNowFavorite = true;
    }

    _cache = items;
    await _persist(items);
    _controller.add(List<FavoriteItemEntity>.unmodifiable(items));
    return isNowFavorite;
  }

  Future<void> removeFavorite({
    required String id,
    required FavoriteType type,
  }) async {
    final items = _loadOrSeed();
    items.removeWhere((item) => item.id == id && item.type == type);
    _cache = items;
    await _persist(items);
    _controller.add(List<FavoriteItemEntity>.unmodifiable(items));
  }
}
