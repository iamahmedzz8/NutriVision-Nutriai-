
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/repositories/goals_repository.dart';

class EnsureUserGoalsUsecase {
  final GoalsRepository repository;

  const EnsureUserGoalsUsecase(this.repository);

  Future<bool> call(
      UserGoalsEntity goals, {
        required String expectedUid,
      }) async {
    final currentRepository = repository;

    if (currentRepository is! GoalsSessionGuard) {
      throw StateError(
        'Goals session protection is unavailable.',
      );
    }

    final guard =
    currentRepository as GoalsSessionGuard;

    guard.ensureSession(expectedUid);

    final existingGoals = await repository.getGoals();

    guard.ensureSession(expectedUid);

    if (existingGoals != null) {
      return false;
    }

    _validateGoals(goals);

    guard.ensureSession(expectedUid);

    final created =
    await repository.createGoalsIfMissing(goals);

    guard.ensureSession(expectedUid);

    return created;
  }

  void _validateGoals(UserGoalsEntity goals) {
    if (goals.dailyCalories <= 0 ||
        goals.dailyProteinGrams <= 0 ||
        goals.dailyCarbsGrams < 0 ||
        goals.dailyFatGrams <= 0 ||
        goals.dailyWaterMl <= 0 ||
        !goals.targetWeightKg.isFinite ||
        goals.targetWeightKg <= 0) {
      throw ArgumentError(
        'Invalid initial nutrition goals.',
      );
    }

    const supportedGoalTypes = {
      'loseWeight',
      'maintainWeight',
      'gainWeight',
    };

    if (!supportedGoalTypes.contains(goals.goalType)) {
      throw ArgumentError(
        'Invalid fitness goal type.',
      );
    }
  }
}
