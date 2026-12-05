
enum FavoriteType { food, recipe, meal }

class FavoriteItemEntity {
  final String id;
  final FavoriteType type;
  final String title;
  final String subtitle;
  final String emoji;
  final int calories;
  final int proteinGrams;

  final String? imageUrl;

  const FavoriteItemEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.calories,
    required this.proteinGrams,
    this.imageUrl,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is FavoriteItemEntity &&
            other.id == id &&
            other.type == type);
  }

  @override
  int get hashCode => Object.hash(id, type);
}
