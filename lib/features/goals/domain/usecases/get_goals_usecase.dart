import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';

class GetGoalsUsecase {
  final GoalsRepository repository;
  const GetGoalsUsecase(this.repository);

  Future<UserGoalsEntity?> call() {
    return repository.getGoals();
  }
}
