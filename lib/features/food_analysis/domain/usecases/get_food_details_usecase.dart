import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';

class GetFoodDetailsUseCase {
  final FoodRepository repository;

  const GetFoodDetailsUseCase(this.repository);

  Future<FoodItemEntity?> call(String id) {
    return repository.getFoodById(id);
  }
}
