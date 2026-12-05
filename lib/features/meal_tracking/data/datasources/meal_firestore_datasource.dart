import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/data/models/meal_model.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

/// Path: users/{uid}/meals/{mealId}
/// Hydration: users/{uid}/hydration/{DD-MM-YYYY}
class MealFirestoreDataSource {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  MealFirestoreDataSource({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _db = firestore,
        _auth = auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('User is not signed in.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _meals =>
      _db.collection('users').doc(_uid).collection('meals');

  CollectionReference<Map<String, dynamic>> get _hydration =>
      _db.collection('users').doc(_uid).collection('hydration');

  Future<MealEntity> createMeal(MealEntity meal) async {
    final ref = _meals.doc();
    final model = MealModel.fromEntity(
      meal.copyWith(id: ref.id, loggedAt: meal.loggedAt ?? DateTime.now()),
    );
    await ref.set(model.toFirestore(isNew: true));
    return MealModel.fromFirestore(await ref.get());
  }

  Future<MealEntity?> getMealById(String id) async {
    final s = await _meals.doc(id).get();
    return s.exists ? MealModel.fromFirestore(s) : null;
  }

  Stream<MealEntity> watchMeal(String id) => _meals
      .doc(id)
      .snapshots()
      .where((s) => s.exists)
      .map(MealModel.fromFirestore);

  Query<Map<String, dynamic>> _range(DateTime startUtc, DateTime endUtc) =>
      _meals
          .where('loggedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startUtc))
          .where('loggedAt', isLessThan: Timestamp.fromDate(endUtc))
          .orderBy('loggedAt', descending: true);

  Future<List<MealEntity>> getMealsByDateRange(
      DateTime startUtc, DateTime endUtc) async =>
      (await _range(startUtc, endUtc).get())
          .docs
          .map(MealModel.fromFirestore)
          .toList();

  Stream<List<MealEntity>> watchMealsByDateRange(
      DateTime startUtc, DateTime endUtc) =>
      _range(startUtc, endUtc)
          .snapshots()
          .map((q) => q.docs.map(MealModel.fromFirestore).toList());

  Future<List<MealEntity>> getMeals() async =>
      (await _meals.orderBy('loggedAt', descending: true).get())
          .docs
          .map(MealModel.fromFirestore)
          .toList();

  Future<void> deleteMeal(String id) => _meals.doc(id).delete();

  Future<MealEntity> addFoodToMeal({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) {
    _checkPositive(servingGrams);
    return _mutateItems(mealId, (items) {
      final list = List<MealFoodItemEntity>.from(items);
      final i = list.indexWhere((e) => e.food.id == food.id);
      if (i >= 0) {
        list[i] = list[i]
            .copyWith(servingGrams: list[i].servingGrams + servingGrams);
      } else {
        list.add(MealFoodItemEntity(food: food, servingGrams: servingGrams));
      }
      return list;
    });
  }

  Future<MealEntity> removeFoodFromMeal({
    required String mealId,
    required String foodId,
  }) =>
      _mutateItems(
          mealId, (items) => items.where((e) => e.food.id != foodId).toList());

  Future<MealEntity> scaleMealServings({
    required String mealId,
    required double multiplier,
  }) {
    _checkPositive(multiplier);
    return _mutateItems(
      mealId,
          (items) => items
          .map((e) => e.copyWith(
          servingGrams:
          (e.servingGrams * multiplier).clamp(10, 2000).toDouble()))
          .toList(),
    );
  }

  Future<MealEntity> updateMealInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) async {
    final ref = _meals.doc(mealId);
    await ref.update({
      'name': name,
      'mealType': mealType,
      'timeLabel': timeLabel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return MealModel.fromFirestore(await ref.get());
  }

  /// Owned by Hisham (AI plans). A plan is not a consumed meal.
  Future<MealEntity> addRecipeToMealPlan(RecipeEntity recipe) {
    throw UnimplementedError('Waiting for Hisham plan DTO.');
  }

  Future<MealEntity> _mutateItems(
      String mealId,
      List<MealFoodItemEntity> Function(List<MealFoodItemEntity>) transform,
      ) {
    final ref = _meals.doc(mealId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError('Meal $mealId not found.');
      final current = MealModel.fromFirestore(snap);
      final items = transform(current.items);
      tx.update(ref, {
        'items':
        items.map((e) => MealFoodItemModel.fromEntity(e).toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return MealModel.fromEntity(current.copyWith(items: items));
    });
  }

  void _checkPositive(double v) {
    if (!v.isFinite || v <= 0) throw ArgumentError('Value must be > 0.');
  }

  static String dayId(DateTime local) =>
      '${local.year}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')}';
  Stream<int> watchWater(String dayId) => _hydration
      .doc(dayId)
      .snapshots()
      .map((s) => (s.data()?['consumedMl'] as num?)?.toInt() ?? 0);

  Future<int> addWater(String dayId, int deltaMl) {
    final ref = _hydration.doc(dayId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = (snap.data()?['consumedMl'] as num?)?.toInt() ?? 0;
      final next = (current + deltaMl).clamp(0, 20000).toInt();
      if (snap.exists) {
        tx.update(ref, {
          'consumedMl': next,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        tx.set(ref, {
          'consumedMl': next,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return next;
    });
  }
}