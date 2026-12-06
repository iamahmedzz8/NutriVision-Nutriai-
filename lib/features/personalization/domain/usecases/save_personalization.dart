import '../entities/personalization_profile.dart';
import '../repositories/personalization_repository.dart';

class SavePersonalization {
  final PersonalizationRepository _repo;
  SavePersonalization(this._repo);

  Future<void> call(PersonalizationProfile profile) =>
      _repo.saveProfile(profile);
}