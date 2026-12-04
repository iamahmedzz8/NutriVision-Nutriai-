import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/personalization_model.dart';

class PersonalizationRemoteDataSource {
  final FirebaseFirestore _db;
  PersonalizationRemoteDataSource(this._db);

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  /// Throws on network errors. Returns null for a new user.
  Future<PersonalizationModel?> get(String uid) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    if (data == null) return null;
    return PersonalizationModel.fromFirestore(data);
  }

  /// merge = true, so the existing Auth fields are not deleted.
  Future<void> save(String uid, PersonalizationModel model) =>
      _doc(uid).set(model.toFirestore(), SetOptions(merge: true));
}