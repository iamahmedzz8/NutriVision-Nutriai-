import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/weight/cubit/weight_state.dart';
import 'package:nutrivision/features/weight/domain/usecases/add_weight_log_usecase.dart';
import 'package:nutrivision/features/weight/domain/usecases/get_weight_logs_usecase.dart';

class WeightCubit extends Cubit<WeightState> {
  final GetWeightLogsUsecase getWeightLogsUseCase;
  final AddWeightLogUsecase addWeightLogUseCase;

  WeightCubit({
    required this.getWeightLogsUseCase,
    required this.addWeightLogUseCase,
  }) : super(const WeightInitial());

  Future<void> loadWeightLogs() async {
    if (isClosed) return;

    emit(const WeightLoading());

    try {
      final logs = await getWeightLogsUseCase();

      if (isClosed) return;

      emit(WeightLoaded(logs));
    } catch (error) {
      if (isClosed) return;

      emit(WeightError(error.toString()));
    }
  }

  Future<void> addWeightLog(double weightKg, {DateTime? loggedAt}) async {
    if (isClosed) return;

    emit(const WeightSaving());

    try {
      await addWeightLogUseCase(weightKg, loggedAt ?? DateTime.now());
      final logs = await getWeightLogsUseCase();

      if (isClosed) return;

      emit(WeightLoaded(logs));
    } catch (error) {
      if (isClosed) return;

      emit(WeightError(error.toString()));
    }
  }
}