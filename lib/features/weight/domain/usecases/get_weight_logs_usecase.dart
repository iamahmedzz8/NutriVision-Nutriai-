import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

class GetWeightLogsUsecase {
  final WeightRepository repository;

  const GetWeightLogsUsecase(this.repository);

  Future<List<WeightLogEntity>> call() {
    return repository.getWeightLogs();
  }
}