import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';

class AddWeightLogUsecase {
  final WeightRepository repository;

  const AddWeightLogUsecase(this.repository);

  Future<void> call(double weightKg, DateTime loggedAt) {
    return repository.addWeightLog(weightKg, loggedAt);
  }
}