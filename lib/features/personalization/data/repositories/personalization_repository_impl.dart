
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/personalization_profile.dart';
import '../../domain/repositories/personalization_repository.dart';
import '../datasources/personalization_remote_data_source.dart';
import '../models/personalization_model.dart';

class PersonalizationRepositoryImpl
    implements
        PersonalizationRepository,
        PersonalizationSessionGuard {
  final PersonalizationRemoteDataSource _remote;
  final FirebaseAuth _auth;

  PersonalizationRepositoryImpl(
      this._remote,
      this._auth,
      );

  @override
  String captureSession() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Not signed in');
    }

    return user.uid;
  }

  @override
  void ensureSession(String expectedUid) {
    if (_auth.currentUser?.uid != expectedUid) {
      throw StateError('User session has changed.');
    }
  }

  @override
  Future<PersonalizationProfile?> getProfile() async {
    final uid = captureSession();

    ensureSession(uid);

    final profile = await _remote.get(uid);

    ensureSession(uid);

    return profile;
  }

  @override
  Future<void> saveProfile(
      PersonalizationProfile profile,
      ) async {
    final uid = captureSession();

    ensureSession(uid);

    await _remote.save(
      uid,
      PersonalizationModel.fromProfile(profile),
    );

    ensureSession(uid);
  }
}
