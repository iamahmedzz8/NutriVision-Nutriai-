import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/models/user_goals_model.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  final GoalsRemoteDataSource remoteDataSource;

  const GoalsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserGoalsEntity?> getGoals() {
    return remoteDataSource.getGoals();
  }

  @override
  Future<void> saveGoals(UserGoalsEntity goals) {
    return remoteDataSource.saveGoals(UserGoalsModel.fromEntity(goals));
  }
}