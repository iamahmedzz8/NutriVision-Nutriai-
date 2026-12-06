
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

  // ==============================
  // Session Protection
  // ==============================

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

  // ==============================
  // Firestore Reference
  // ==============================

  DocumentReference<Map<String, dynamic>> _goalsDoc(
      String uid,
      ) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection('goals')
        .doc('current');
  }

  // ==============================
  // Get Goals
  // ==============================

  Future<UserGoalsModel?> getGoals() async {
    final uid = currentUid;

    ensureSession(uid);

    final snapshot = await _goalsDoc(uid).get();

    ensureSession(uid);

    if (!snapshot.exists) {
      return null;
    }

    return UserGoalsModel.fromFirestore(snapshot);
  }

  // ==============================
  // Watch Goals
  // ==============================

  Stream<UserGoalsModel?> watchGoals() {
    final uid = currentUid;

    ensureSession(uid);

    return _goalsDoc(uid).snapshots().map((snapshot) {
      ensureSession(uid);

      if (!snapshot.exists) {
        return null;
      }

      return UserGoalsModel.fromFirestore(snapshot);
    });
  }

  // ==============================
  // Save Goals
  // ==============================

  Future<void> saveGoals(UserGoalsModel goals) async {
    final uid = currentUid;

    ensureSession(uid);

    await _goalsDoc(uid).set(
      goals.toFirestore(),
      SetOptions(merge: true),
    );

    ensureSession(uid);
  }

  // ==============================
  // Create Initial Goals
  // ==============================

  Future<bool> createGoalsIfMissing(
      UserGoalsModel goals,
      ) async {
    final uid = currentUid;

    ensureSession(uid);

    final document = _goalsDoc(uid);

    final created = await firestore.runTransaction<bool>(
          (transaction) async {
        ensureSession(uid);

        final snapshot = await transaction.get(document);

        ensureSession(uid);

        if (snapshot.exists) {
          return false;
        }

        transaction.set(
          document,
          goals.toFirestore(),
        );

        return true;
      },
    );

    ensureSession(uid);

    return created;
  }
}
