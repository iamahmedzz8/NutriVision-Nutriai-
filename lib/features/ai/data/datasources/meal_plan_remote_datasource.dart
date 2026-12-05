
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrivision/features/ai/data/models/meal_plan_firestore_mapper.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class MealPlanRemoteDataSource {
  static const String plansCollection = 'meal_plans';

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  MealPlanRemoteDataSource({
    required this.firestore,
    required this.auth,
  });

  // ==============================
  // Authentication
  // ==============================

  String? get uid => auth.currentUser?.uid;

  void _ensureSession(String expectedUid) {
    if (uid != expectedUid) {
      throw StateError(
        'Authentication session changed.',
      );
    }
  }

  CollectionReference<Map<String, dynamic>> _plans(
      String uid,
      ) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection(plansCollection);
  }

  // ==============================
  // Save Meal Plan
  // ==============================

  Future<void> savePlan({
    required String uid,
    required MealPlanEntity plan,
  }) async {
    _ensureSession(uid);

    if (plan.id.trim().isEmpty ||
        plan.id.contains('/') ||
        plan.id.startsWith('recipe_') ||
        plan.days.isEmpty ||
        plan.days.every((day) => day.meals.isEmpty)) {
      throw ArgumentError('Invalid meal plan.');
    }

    final ref = _plans(uid).doc(plan.id);

    final start = _startOfDay(plan.createdAt);

    final end = start.add(
      Duration(days: plan.days.length - 1),
    );

    final days = MealPlanFirestoreMapper.daysToFirestore(
      plan.days,
    );

    await firestore.runTransaction((transaction) async {
      _ensureSession(uid);

      final existing = await transaction.get(ref);

      _ensureSession(uid);

      transaction.set(
        ref,
        {
          'schemaVersion': 1,
          'kind': 'plan',
          'name': plan.title,
          'startDate': Timestamp.fromDate(start),
          'endDate': Timestamp.fromDate(end),
          'days': days,
          'updatedAt': FieldValue.serverTimestamp(),
          if (!existing.exists)
            'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });

    _ensureSession(uid);
  }

  // ==============================
  // Save Planned Recipe
  // ==============================

  Future<void> savePlannedRecipe({
    required String uid,
    required RecipeEntity recipe,
  }) async {
    _ensureSession(uid);

    if (recipe.id.trim().isEmpty ||
        recipe.title.trim().isEmpty) {
      throw ArgumentError(
        'Invalid planned recipe.',
      );
    }

    final encodedId = base64Url
        .encode(utf8.encode(recipe.id))
        .replaceAll('=', '');

    final ref = _plans(uid).doc(
      'recipe_$encodedId',
    );

    await firestore.runTransaction((transaction) async {
      _ensureSession(uid);

      final existing = await transaction.get(ref);

      _ensureSession(uid);

      transaction.set(
        ref,
        {
          'schemaVersion': 1,
          'kind': 'recipe',
          'name': recipe.title,
          'recipeId': recipe.id,
          'description': recipe.description,
          'emoji': recipe.emoji,
          'isAiGenerated': recipe.isAiGenerated,
          'rating': recipe.rating,
          'calories': recipe.calories,
          'proteinGrams': recipe.proteinGrams,
          'carbsGrams': recipe.carbsGrams,
          'fatGrams': recipe.fatGrams,
          'prepTimeLabel': recipe.prepTimeLabel,
          'difficulty': recipe.difficulty,
          'ingredients': recipe.ingredients,
          'steps': recipe.steps,
          'updatedAt': FieldValue.serverTimestamp(),
          if (!existing.exists)
            'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });

    _ensureSession(uid);
  }

  // ==============================
  // Get Saved Plans
  // ==============================

  Future<List<MealPlanEntity>> getSavedPlans({
    required String uid,
  }) async {
    _ensureSession(uid);

    final snapshot = await _plans(uid).get();

    _ensureSession(uid);

    return [
      for (final doc in snapshot.docs)
        if (doc.data()['kind'] != 'recipe')
          _planFromDoc(doc),
    ];
  }

  // ==============================
  // Firestore Mapping
  // ==============================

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
