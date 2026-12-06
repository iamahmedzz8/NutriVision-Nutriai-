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

  CollectionReference<Map<String, dynamic>> get _weightLogs {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('No signed-in user.');
    }

    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('weight_logs');
  }

  Future<List<WeightLogModel>> getWeightLogs() async {
    final snapshot = await _weightLogs.orderBy('loggedAt').get();

    return snapshot.docs.map(WeightLogModel.fromFirestore).toList();
  }

  Future<void> addWeightLog(double weightKg, DateTime loggedAt) async {
    final model = WeightLogModel(
      id: '',
      weightKg: weightKg,
      loggedAt: loggedAt,
    );

    await _weightLogs.add(model.toFirestore());
  }
}