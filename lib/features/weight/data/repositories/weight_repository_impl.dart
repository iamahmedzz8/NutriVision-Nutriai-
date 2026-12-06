import 'package:nutrivision/features/weight/data/datasources/weight_remote_data_source.dart';
import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

class WeightRepositoryImpl implements WeightRepository {
  final WeightRemoteDataSource remoteDataSource;

  const WeightRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<WeightLogEntity>> getWeightLogs() {
    return remoteDataSource.getWeightLogs();
  }

  @override
  Future<void> addWeightLog(double weightKg, DateTime loggedAt) {
    return remoteDataSource.addWeightLog(weightKg, loggedAt);
  }
}