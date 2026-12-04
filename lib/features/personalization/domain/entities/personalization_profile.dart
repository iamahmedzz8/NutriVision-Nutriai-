enum Gender { male, female }

enum FitnessGoal { loseWeight, maintainWeight, gainWeight }

enum ActivityLevel { sedentary, light, moderate, high, veryHigh }

enum DietType { none, vegetarian, vegan, keto, lowCarb, halal }

class PersonalizationProfile {
  final Gender gender;
  final int age;
  final num heightCm;
  final num weightKg;
  final num? targetWeightKg;
  final FitnessGoal goal;
  final ActivityLevel activityLevel;
  final DietType dietType;
  final List<String> allergies;
  final List<String> dislikedFoods;
  final List<String> dietaryRestrictions;
  final bool onboardingCompleted;

  const PersonalizationProfile({
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.targetWeightKg,
    required this.goal,
    required this.activityLevel,
    required this.dietType,
    this.allergies = const [],
    this.dislikedFoods = const [],
    this.dietaryRestrictions = const [],
    this.onboardingCompleted = false,
  });
}