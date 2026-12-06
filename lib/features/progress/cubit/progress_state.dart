
import 'package:nutrivision/features/progress/cubit/progress_cubit.dart';

abstract class ProgressState {
  const ProgressState();
}

class ProgressInitial extends ProgressState {
  const ProgressInitial();
}

class ProgressLoading extends ProgressState {
  const ProgressLoading();
}

class ProgressLoaded extends ProgressState {
  final ProgressPeriod period;

  final List<double> calorieBars;
  final List<DateTime> barDates;

  final int highlightIndex;
  final int averageCalories;
  final int averageProtein;

  final double proteinProgress;
  final double waterLiters;
  final double waterProgress;

  final int activeDays;
  final int periodDays;

  final bool sevenDayStreak;
  final bool proteinGoalHit;
  final bool healthyMealsAchievement;
  final bool calorieGoalAchieved;

  final List<double> weightPoints;

  // Whether the user has saved valid targets.
  final bool hasCalorieGoal;
  final bool hasProteinGoal;
  final bool hasWaterGoal;

  const ProgressLoaded({
    required this.period,
    required this.calorieBars,
    required this.barDates,
    required this.highlightIndex,
    required this.averageCalories,
    required this.averageProtein,
    required this.proteinProgress,
    required this.waterLiters,
    required this.waterProgress,
    required this.activeDays,
    required this.periodDays,
    required this.sevenDayStreak,
    required this.proteinGoalHit,
    required this.healthyMealsAchievement,
    required this.calorieGoalAchieved,
    required this.weightPoints,
    this.hasCalorieGoal = false,
    this.hasProteinGoal = false,
    this.hasWaterGoal = false,
  });
}

class ProgressError extends ProgressState {
  final String message;

  const ProgressError(this.message);
}
