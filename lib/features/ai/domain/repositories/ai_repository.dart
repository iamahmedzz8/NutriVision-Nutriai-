
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';

abstract class AiRepository {
  Future<MealPlanEntity> generateMealPlan({required String prompt});

  Future<String> sendMessage({required String message});
}
