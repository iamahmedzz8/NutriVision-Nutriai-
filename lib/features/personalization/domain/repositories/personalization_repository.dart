
import '../entities/personalization_profile.dart';

abstract class PersonalizationRepository {
  /// null = signed in but setup not finished (new user).
  /// Throws on read failure so the UI can show Retry.
  Future<PersonalizationProfile?> getProfile();

  Future<void> saveProfile(
      PersonalizationProfile profile,
      );
}

abstract class PersonalizationSessionGuard {
  String captureSession();

  void ensureSession(String expectedUid);
}
