import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/personalization_profile.dart';

class PersonalizationModel extends PersonalizationProfile {
  const PersonalizationModel({
    required super.gender,
    required super.age,
    required super.heightCm,
    required super.weightKg,
    super.targetWeightKg,
    required super.goal,
    required super.activityLevel,
    required super.dietType,
    super.allergies,
    super.dislikedFoods,
    super.dietaryRestrictions,
    super.onboardingCompleted,
  });

  factory PersonalizationModel.fromProfile(PersonalizationProfile p) =>
      PersonalizationModel(
        gender: p.gender,
        age: p.age,
        heightCm: p.heightCm,
        weightKg: p.weightKg,
        targetWeightKg: p.targetWeightKg,
        goal: p.goal,
        activityLevel: p.activityLevel,
        dietType: p.dietType,
        allergies: p.allergies,
        dislikedFoods: p.dislikedFoods,
        dietaryRestrictions: p.dietaryRestrictions,
        onboardingCompleted: p.onboardingCompleted,
      );

  /// Returns null if setup is not finished or the data is incomplete.
  static PersonalizationModel? fromFirestore(Map<String, dynamic> d) {
    try {
      if (d['onboardingCompleted'] != true) return null;
      return PersonalizationModel(
        gender: Gender.values.byName(d['gender'] as String),
        age: (d['age'] as num).toInt(),
        heightCm: d['heightCm'] as num,
        weightKg: d['weightKg'] as num,
        targetWeightKg: d['targetWeightKg'] as num?,
        goal: FitnessGoal.values.byName(d['goal'] as String),
        activityLevel:
        ActivityLevel.values.byName(d['activityLevel'] as String),
        dietType: DietType.values.byName(d['dietType'] as String),
        allergies: List<String>.from(d['allergies'] ?? const []),
        dislikedFoods: List<String>.from(d['dislikedFoods'] ?? const []),
        dietaryRestrictions:
        List<String>.from(d['dietaryRestrictions'] ?? const []),
        onboardingCompleted: true,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toFirestore() => {
    'gender': gender.name,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'targetWeightKg': targetWeightKg,
    'goal': goal.name,
    'activityLevel': activityLevel.name,
    'dietType': dietType.name,
    'allergies': allergies,
    'dislikedFoods': dislikedFoods,
    'dietaryRestrictions': dietaryRestrictions,
    'onboardingCompleted': onboardingCompleted,
    'updatedAt': FieldValue.serverTimestamp(),

  };
}