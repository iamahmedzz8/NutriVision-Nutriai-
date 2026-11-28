import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class MealDetailsState {
  final bool isLoading;
  final String? errorMessage;
  final MealEntity? meal;

  const MealDetailsState({
    this.isLoading = false,
    this.errorMessage,
    this.meal,
  });

  MealDetailsState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    MealEntity? meal,
  }) {
    return MealDetailsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      meal: meal ?? this.meal,
    );
  }
}
