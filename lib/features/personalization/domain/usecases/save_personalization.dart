
import 'package:nutrivision/features/goals/domain/services/nutrition_goals_calculator.dart';
import 'package:nutrivision/features/goals/domain/usecases/ensure_user_goals_usecase.dart';

import '../entities/personalization_profile.dart';
import '../repositories/personalization_repository.dart';

class SavePersonalization {
  final PersonalizationRepository _repo;

  final NutritionGoalsCalculator? calculator;
  final EnsureUserGoalsUsecase? ensureUserGoals;
  final void Function(Object error, StackTrace stackTrace)?
  onGoalsError;

  SavePersonalization(
      this._repo, {
        this.calculator,
        this.ensureUserGoals,
        this.onGoalsError,
      });

  Future<void> call(
      PersonalizationProfile profile, {
        bool confirmedGeneralAdultUse = false,
        int? dailyWaterMl,
      }) async {
    final repository = _repo;

    final guard =
    repository is PersonalizationSessionGuard
        ? repository as PersonalizationSessionGuard
        : null;

    final uid = guard?.captureSession();

    await repository.saveProfile(profile);

    if (guard != null && uid != null) {
      guard.ensureSession(uid);
    }

    final goalsCalculator = calculator;
    final ensureGoals = ensureUserGoals;

    if (goalsCalculator == null ||
        ensureGoals == null ||
        guard == null ||
        uid == null ||
        !confirmedGeneralAdultUse ||
        dailyWaterMl == null) {
      return;
    }

    try {
      final goals = goalsCalculator.calculateInitialGoals(
        profile,
        confirmedGeneralAdultUse:
        confirmedGeneralAdultUse,
        dailyWaterMl: dailyWaterMl,
      );

      if (goals == null) return;

      guard.ensureSession(uid);

      await ensureGoals(
        goals,
        expectedUid: uid,
      );

      guard.ensureSession(uid);
    } catch (error, stackTrace) {
      guard.ensureSession(uid);

      onGoalsError?.call(error, stackTrace);
    }
  }
}
