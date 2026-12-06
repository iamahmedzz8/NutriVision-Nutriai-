
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

class AddWeightLogUsecase {
  final WeightRepository repository;

  const AddWeightLogUsecase(this.repository);

  Future<void> call(
      double weightKg,
      DateTime loggedAt,
      ) async {
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError(
        'Weight must be a finite positive number.',
      );
    }

    await repository.addWeightLog(
      weightKg,
      loggedAt.toUtc(),
    );
  }
}
