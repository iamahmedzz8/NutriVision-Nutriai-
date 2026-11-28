import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';

class GetMealDetailsUseCase {
  final MealRepository repository;

  const GetMealDetailsUseCase(this.repository);

  Future<MealEntity?> call(String mealId) => repository.getMealById(mealId);

  Stream<MealEntity> watch(String mealId) => repository.watchMeal(mealId);
}
