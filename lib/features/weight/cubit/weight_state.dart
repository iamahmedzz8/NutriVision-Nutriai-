import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';

abstract class WeightState {
  const WeightState();
}

class WeightInitial extends WeightState {
  const WeightInitial();
}

class WeightLoading extends WeightState {
  const WeightLoading();
}

class WeightLoaded extends WeightState {
  final List<WeightLogEntity> logs;

  const WeightLoaded(this.logs);
}

class WeightSaving extends WeightState {
  const WeightSaving();
}

class WeightError extends WeightState {
  final String message;

  const WeightError(this.message);
}