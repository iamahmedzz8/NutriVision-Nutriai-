
import 'package:nutrivision/features/ai/data/datasources/meal_plan_remote_datasource.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/ai/domain/repositories/meal_plan_repository.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class MealPlanRepositoryImpl implements MealPlanRepository {
  final MealPlanRemoteDataSource? remote;
  final MealMockDataSource localMeals;

  final Map<String, MealPlanEntity> _localPlans = {};

  MealPlanRepositoryImpl({
    required this.remote,
    required this.localMeals,
  });

  @override
  bool get isRemote => remote != null;

  @override

  @override
  Future<int> savePlan(MealPlanEntity plan) async {
    final mealCount = plan.days.fold<int>(
      0,
          (sum, day) => sum + day.meals.length,
    );

    if (mealCount == 0) return 0;

    final remoteDataSource = remote;

    if (remoteDataSource != null) {
      final uid = remoteDataSource.uid;

      if (uid == null) {
        throw StateError('Not signed in.');
      }

      await remoteDataSource.savePlan(
        uid: uid,
        plan: plan,
      );

      return mealCount;
    }

    await _saveLocalMeals(plan);

    _localPlans[plan.id] = plan;

    return mealCount;
  }


  @override

  @override
  Future<List<MealPlanEntity>> getSavedPlans() async {
    final remoteDataSource = remote;

    if (remoteDataSource != null) {
      final uid = remoteDataSource.uid;

      if (uid == null) {
        throw StateError('Not signed in.');
      }

      final plans = await remoteDataSource.getSavedPlans(
        uid: uid,
      );

      if (remoteDataSource.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      return plans;
    }

    return _localPlans.values.toList();
  }


  Future<void> _saveLocalMeals(
      MealPlanEntity plan,
      ) async {
    for (final day in plan.days) {
      for (final meal in day.meals) {
        await localMeals.addPlannedMeal(
          id: 'meal_plan_${plan.id}_d${day.dayNumber}_${meal.type}',
          name: meal.foods
              .map((food) => food.name)
              .join(', '),
          mealType: 'Planned Meal',
          emoji: _emoji(meal.type),
          items: [
            for (final food in meal.foods)
              _itemFrom(food),
          ],
        );
      }
    }
  }

  static String _emoji(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return '\u{1F963}';

      case 'lunch':
        return '\u{1F357}';

      case 'dinner':
        return '\u{1F41F}';

      case 'snack':
      case 'snacks':
        return '\u{1F34E}';

      default:
        return '\u{1F37D}';
    }
  }

  static MealFoodItemEntity _itemFrom(
      PlannedFood food,
      ) {
    final grams =
    food.grams <= 0 ? 100.0 : food.grams;

    double per100(num total) =>
        total / grams * 100;

    final slug = food.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');

    return MealFoodItemEntity(
      food: FoodItemEntity(
        id: 'plan_$slug',
        name: food.name,
        preparation: '',
        emoji: _emoji('snack'),
        category: 'Meal plan',
        servingLabel: '${grams.round()} g',
        defaultServingGrams: grams,
        caloriesPer100g: per100(food.calories),
        proteinPer100g: per100(food.proteinGrams),
        carbsPer100g: per100(food.carbsGrams),
        fatPer100g: per100(food.fatGrams),
        source: FoodSource.manual,
      ),
      servingGrams: grams,
    );
  }
}
