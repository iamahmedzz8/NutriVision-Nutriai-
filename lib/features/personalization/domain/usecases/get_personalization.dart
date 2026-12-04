import '../entities/personalization_profile.dart';
import '../repositories/personalization_repository.dart';

class GetPersonalization {
  final PersonalizationRepository _repo;
  GetPersonalization(this._repo);

  Future<PersonalizationProfile?> call() => _repo.getProfile();
}