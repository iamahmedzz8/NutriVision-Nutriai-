import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

enum HomeStatus { loading, error, empty, success }

class HomeState {
  final HomeStatus status;
  final List<MealEntity> meals;
  final int waterMl;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.loading,
    this.meals = const [],
    this.waterMl = 0,
    this.errorMessage,
  });

  double get totalCalories =>
      meals.fold<double>(0, (s, m) => s + m.exactTotalCalories);
  double get totalProtein =>
      meals.fold<double>(0, (s, m) => s + m.exactTotalProtein);
  double get totalCarbs =>
      meals.fold<double>(0, (s, m) => s + m.exactTotalCarbs);
  double get totalFat =>
      meals.fold<double>(0, (s, m) => s + m.exactTotalFat);

  HomeState copyWith({
    HomeStatus? status,
    List<MealEntity>? meals,
    int? waterMl,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      meals: meals ?? this.meals,
      waterMl: waterMl ?? this.waterMl,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
