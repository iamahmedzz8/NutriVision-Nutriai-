import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';

abstract class WeightRepository {
  Future<List<WeightLogEntity>> getWeightLogs();

  Future<void> addWeightLog(
      double weightKg,
      DateTime loggedAt,
      );
}

abstract class WeightSessionGuard {
  String captureSession();

  void ensureSession(String expectedUid);
}