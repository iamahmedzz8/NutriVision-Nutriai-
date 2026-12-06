
import 'package:nutrivision/features/weight/data/datasources/weight_remote_data_source.dart';
import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

class WeightRepositoryImpl
    implements WeightRepository, WeightSessionGuard {
  final WeightRemoteDataSource remoteDataSource;

  const WeightRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  String captureSession() {
    return remoteDataSource.currentUid;
  }

  @override
  void ensureSession(String expectedUid) {
    remoteDataSource.ensureSession(expectedUid);
  }

  @override
  Future<List<WeightLogEntity>> getWeightLogs() {
    return remoteDataSource.getWeightLogs();
  }

  @override
  Future<void> addWeightLog(
      double weightKg,
      DateTime loggedAt,
      ) {
    return remoteDataSource.addWeightLog(
      weightKg,
      loggedAt,
    );
  }
}
