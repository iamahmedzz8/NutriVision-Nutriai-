import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
abstract class MealPlanRepository {
  bool get isRemote;
  Future<int> savePlan(MealPlanEntity plan);

  Future<List<MealPlanEntity>> getSavedPlans();
}
