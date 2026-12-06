import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrivision/features/goals/data/models/user_goals_model.dart';

class GoalsRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  const GoalsRemoteDataSource({
    required this.firestore,
    required this.auth,
  });

  DocumentReference<Map<String, dynamic>> get _goalsDoc {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('No signed-in user.');
    }

    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .doc('current');
  }

  Future<UserGoalsModel?> getGoals() async {
    final snapshot = await _goalsDoc.get();

    if (!snapshot.exists) {
      return null;
    }

    return UserGoalsModel.fromFirestore(snapshot);
  }

  Future<void> saveGoals(UserGoalsModel goals) async {
    await _goalsDoc.set(goals.toFirestore(), SetOptions(merge: true));
  }
}