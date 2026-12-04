import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';

abstract class GoalsRepository {
  Future<UserGoalsEntity?> getGoals();

  Future<void> saveGoals(UserGoalsEntity goals);
}