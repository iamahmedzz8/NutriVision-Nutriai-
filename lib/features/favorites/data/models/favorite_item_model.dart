
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';

class FavoriteItemModel extends FavoriteItemEntity {
  const FavoriteItemModel({
    required super.id,
    required super.type,
    required super.title,
    required super.subtitle,
    required super.emoji,
    required super.calories,
    required super.proteinGrams,
    super.imageUrl,
  });

  factory FavoriteItemModel.fromEntity(
      FavoriteItemEntity entity,
      ) {
    return FavoriteItemModel(
      id: entity.id,
      type: entity.type,
      title: entity.title,
      subtitle: entity.subtitle,
      emoji: entity.emoji,
      calories: entity.calories,
      proteinGrams: entity.proteinGrams,
      imageUrl: entity.imageUrl,
    );
  }

  factory FavoriteItemModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return FavoriteItemModel(
      id: json['id'] as String,
      type: FavoriteType.values.byName(
        json['type'] as String,
      ),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      emoji: json['emoji'] as String,
      calories: json['calories'] as int,
      proteinGrams: json['proteinGrams'] as int,
      imageUrl: json['imageUrl'] is String
          ? json['imageUrl'] as String
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'subtitle': subtitle,
      'emoji': emoji,
      'calories': calories,
      'proteinGrams': proteinGrams,
      'imageUrl': imageUrl,
    };
  }
}
