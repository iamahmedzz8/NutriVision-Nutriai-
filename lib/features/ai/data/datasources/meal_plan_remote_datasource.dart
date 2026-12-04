
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrivision/features/ai/data/models/meal_plan_firestore_mapper.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';

class MealPlanRemoteDataSource {
  static const String plansCollection = 'meal_plans';

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  MealPlanRemoteDataSource({
    required this.firestore,
    required this.auth,
  });

  String? get uid => auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _plans(
      String uid,
      ) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection(plansCollection);
  }

  Future<void> savePlan({
    required String uid,
    required MealPlanEntity plan,
  }) async {
    final ref = _plans(uid).doc(plan.id);
    final existing = await ref.get();

    final start = _startOfDay(plan.createdAt);

    final end = start.add(
      Duration(days: plan.days.length - 1),
    );

    await ref.set(
      {
        'name': plan.title,
        'startDate': Timestamp.fromDate(start),
        'endDate': Timestamp.fromDate(end),
        'days': MealPlanFirestoreMapper.daysToFirestore(
          plan.days,
        ),
        'updatedAt': FieldValue.serverTimestamp(),
        if (!existing.exists)
          'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<MealPlanEntity>> getSavedPlans({
    required String uid,
  }) async {
    final snapshot = await _plans(uid).get();

    return [
      for (final doc in snapshot.docs)
        _planFromDoc(doc),
    ];
  }

  MealPlanEntity _planFromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data();
    final rawName = data['name'];

    final name =
    rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : 'AI meal plan';

    return MealPlanEntity(
      id: doc.id,
      title: name,
      days: MealPlanFirestoreMapper.daysFromFirestore(
        data['days'],
      ),
      createdAt:
      _date(data['startDate']) ?? DateTime.now(),
    );
  }

  static DateTime _startOfDay(DateTime value) {
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
    );
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}
