import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';

class GetFoodByBarcodeUseCase {
  final FoodRepository repository;

  const GetFoodByBarcodeUseCase(this.repository);

  Future<FoodItemEntity?> call(String barcode) {
    return repository.getFoodByBarcode(barcode);
  }
}
