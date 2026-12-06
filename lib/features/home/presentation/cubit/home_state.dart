
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

enum HomeStatus {
  loading,
  error,
  empty,
  success,
}

enum HomeGoalsStatus {
  loading,
  unavailable,
  available,
  error,
}

class HomeState {
  final HomeStatus status;

  final List<MealEntity> meals;

  final int waterMl;

  final String? errorMessage;

  final UserGoalsEntity? goals;

  final HomeGoalsStatus goalsStatus;

  const HomeState({
    this.status = HomeStatus.loading,
    this.meals = const [],
    this.waterMl = 0,
    this.errorMessage,
    this.goals,
    this.goalsStatus = HomeGoalsStatus.loading,
  });

  // ==============================
  // Nutrition totals
  // ==============================

  double get totalCalories =>
      meals.fold<double>(
        0,
            (s, m) => s + m.exactTotalCalories,
      );

  double get totalProtein =>
      meals.fold<double>(
        0,
            (s, m) => s + m.exactTotalProtein,
      );

  double get totalCarbs =>
      meals.fold<double>(
        0,
            (s, m) => s + m.exactTotalCarbs,
      );

  double get totalFat =>
      meals.fold<double>(
        0,
            (s, m) => s + m.exactTotalFat,
      );

  // ==============================
  // Nutrition goals status
  // ==============================

  bool get hasGoals =>
      goalsStatus == HomeGoalsStatus.available &&
          goals != null;

  bool get goalsFailed =>
      goalsStatus == HomeGoalsStatus.error;

  bool get goalsLoading =>
      goalsStatus == HomeGoalsStatus.loading;

  // ==============================
  // Copy state
  // ==============================

  HomeState copyWith({
    HomeStatus? status,
    List<MealEntity>? meals,
    int? waterMl,
    String? errorMessage,
    UserGoalsEntity? goals,
    HomeGoalsStatus? goalsStatus,
    bool clearError = false,
    bool clearGoals = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      meals: meals ?? this.meals,
      waterMl: waterMl ?? this.waterMl,

      errorMessage: clearError
          ? null
          : (errorMessage ?? this.errorMessage),

      goals: clearGoals
          ? null
          : (goals ?? this.goals),

      goalsStatus:
      goalsStatus ?? this.goalsStatus,
    );
  }
}
