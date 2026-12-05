import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class HomeMealsAdapter implements HomeMealsSource {
  final MealFirestoreDataSource dataSource;

  const HomeMealsAdapter(this.dataSource);

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
    DateTime startUtc,
    DateTime endUtc,
  ) {
    try {
      return dataSource.watchMealsByDateRange(startUtc, endUtc);
    } catch (e, st) {
      return Stream<List<MealEntity>>.error(e, st);
    }
  }
}

class HomeWaterAdapter implements HomeWaterSource {
  final MealFirestoreDataSource dataSource;

  const HomeWaterAdapter(this.dataSource);

  @override
  Stream<int> watchWater(String dayId) {
    try {
      return dataSource.watchWater(dayId);
    } catch (e, st) {
      return Stream<int>.error(e, st);
    }
  }

  @override
  Future<int> addWater(String dayId, int deltaMl) =>
      dataSource.addWater(dayId, deltaMl);
}
