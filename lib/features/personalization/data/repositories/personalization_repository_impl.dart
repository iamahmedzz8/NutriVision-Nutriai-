import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/personalization_profile.dart';
import '../../domain/repositories/personalization_repository.dart';
import '../datasources/personalization_remote_data_source.dart';
import '../models/personalization_model.dart';

class PersonalizationRepositoryImpl implements PersonalizationRepository {
  final PersonalizationRemoteDataSource _remote;
  final FirebaseAuth _auth;
  PersonalizationRepositoryImpl(this._remote, this._auth);

  String _uid() {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    return user.uid;
  }

  @override
  Future<PersonalizationProfile?> getProfile() => _remote.get(_uid());

  @override
  Future<void> saveProfile(PersonalizationProfile profile) =>
      _remote.save(_uid(), PersonalizationModel.fromProfile(profile));
}