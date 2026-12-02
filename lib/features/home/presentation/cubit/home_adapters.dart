import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';

class HomeMealsAdapter implements HomeMealsSource {
  final MealRepository repository;

  const HomeMealsAdapter(this.repository);

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
    DateTime startUtc,
    DateTime endUtc,
  ) {
    return repository.watchMealsByDateRange(startUtc, endUtc);
  }
}

class HomeWaterAdapter implements HomeWaterSource {
  final MealFirestoreDataSource dataSource;

  const HomeWaterAdapter(this.dataSource);

  @override
  Stream<int> watchWater(String dayId) => dataSource.watchWater(dayId);

  @override
  Future<int> addWater(String dayId, int deltaMl) =>
      dataSource.addWater(dayId, deltaMl);
}
