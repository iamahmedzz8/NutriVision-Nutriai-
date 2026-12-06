
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';

abstract class GoalsRepository {
  Future<UserGoalsEntity?> getGoals();

  Future<void> saveGoals(UserGoalsEntity goals);

  Stream<UserGoalsEntity?> watchGoals();

  Future<bool> createGoalsIfMissing(
      UserGoalsEntity goals,
      );
}

abstract class GoalsSessionGuard {
  String captureSession();

  void ensureSession(String expectedUid);
}
