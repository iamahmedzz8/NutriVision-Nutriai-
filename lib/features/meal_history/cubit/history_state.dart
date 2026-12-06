import 'package:nutrivision/features/meal_history/cubit/history_cubit.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

abstract class HistoryState {
  const HistoryState();
}

class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final HistoryPeriod period;
  final List<MealEntity> meals;
  final int totalCalories;
  final int targetCalories;

  const HistoryLoaded({
    required this.period,
    required this.meals,
    required this.totalCalories,
    required this.targetCalories,
  });
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError(this.message);
}