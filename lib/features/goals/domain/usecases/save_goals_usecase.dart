import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';

class SaveGoalsUsecase {
  final GoalsRepository repository;
  const SaveGoalsUsecase(this.repository);

  Future<void> call(UserGoalsEntity goals) {
    return repository.saveGoals(goals);
  }
}
