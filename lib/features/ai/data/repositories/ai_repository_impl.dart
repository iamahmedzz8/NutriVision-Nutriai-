
import 'package:nutrivision/features/ai/data/datasources/ai_demo_datasource.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/ai/domain/repositories/ai_repository.dart';

class AiRepositoryImpl implements AiRepository {
  final AiDemoDataSource _demoDataSource;

  AiRepositoryImpl(this._demoDataSource);

  @override
  Future<MealPlanEntity> generateMealPlan({required String prompt}) async {
    if (prompt.trim().isEmpty) {
      throw ArgumentError('prompt is empty');
    }
    return _demoDataSource.generateMealPlan(prompt: prompt);
  }

  @override
  Future<String> sendMessage({required String message}) async {
    if (message.trim().isEmpty) {
      throw ArgumentError('message is empty');
    }
    return _demoDataSource.sendMessage(message: message);
  }
}
