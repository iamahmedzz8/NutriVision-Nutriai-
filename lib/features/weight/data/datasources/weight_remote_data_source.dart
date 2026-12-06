
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrivision/features/weight/data/models/weight_log_model.dart';

class WeightRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  const WeightRemoteDataSource({
    required this.firestore,
    required this.auth,
  });

  String get currentUid {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('No signed-in user.');
    }

    return user.uid;
  }

  void ensureSession(String expectedUid) {
    if (auth.currentUser?.uid != expectedUid) {
      throw StateError('User session has changed.');
    }
  }

  CollectionReference<Map<String, dynamic>> _weightLogs(
      String uid,
      ) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection('weight_logs');
  }

  Future<List<WeightLogModel>> getWeightLogs() async {
    final uid = currentUid;

    ensureSession(uid);

    final snapshot = await _weightLogs(uid)
        .orderBy('loggedAt')
        .get();

    ensureSession(uid);

    return snapshot.docs
        .map(WeightLogModel.fromFirestore)
        .toList();
  }

  Future<void> addWeightLog(
      double weightKg,
      DateTime loggedAt,
      ) async {
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError(
        'Weight must be a finite positive number.',
      );
    }

    final uid = currentUid;

    ensureSession(uid);

    final model = WeightLogModel(
      id: '',
      weightKg: weightKg,
      loggedAt: loggedAt.toUtc(),
    );

    await _weightLogs(uid).add(
      model.toFirestore(),
    );

    ensureSession(uid);
  }
}
