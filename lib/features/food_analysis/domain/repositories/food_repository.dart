import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

abstract class FoodRepository {
  Future<List<FoodItemEntity>> searchFoods({
    String query = '',
    String? category,
    FoodSortBy sortBy = FoodSortBy.calories,
  });

  Future<FoodItemEntity?> getFoodById(String id);

  Future<FoodItemEntity?> getFoodByBarcode(
      String barcode,
      );

  List<String> getPopularCategories();
}
