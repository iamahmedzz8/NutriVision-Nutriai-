import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/goals/cubit/goals_state.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/usecases/get_goals_usecase.dart';
import 'package:nutrivision/features/goals/domain/usecases/save_goals_usecase.dart';

class GoalsCubit extends Cubit<GoalsState> {
  final GetGoalsUsecase  getGoalsUseCase;
  final SaveGoalsUsecase saveGoalsUseCase;

  GoalsCubit({
    required this.getGoalsUseCase,
    required this.saveGoalsUseCase,
  }) : super(const GoalsInitial());

  Future<void> loadGoals() async {
    if (isClosed) return;

    emit(const GoalsLoading());

    try {
      final goals = await getGoalsUseCase();

      if (isClosed) return;

      emit(GoalsLoaded(goals));
    } catch (error) {
      if (isClosed) return;

      emit(GoalsError(error.toString()));
    }
  }

  Future<void> saveGoals(UserGoalsEntity goals) async {
    if (isClosed) return;

    emit(const GoalsSaving());

    try {
      await saveGoalsUseCase(goals);

      if (isClosed) return;

      emit(GoalsSaved(goals));
    } catch (error) {
      if (isClosed) return;

      emit(GoalsError(error.toString()));
    }
  }
}