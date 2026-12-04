import '../../domain/entities/personalization_profile.dart';

enum PersonalizationStatus {
  loading,    // reading the profile after login
  loadFailed, // show Retry, never assume "new user"
  editing,    // user is filling the steps
  saving,
  saveFailed, // show error + Retry
  completed,  // already set up, or saved successfully -> go Home
}

class PersonalizationState {
  final PersonalizationStatus status;
  final int step; // 0 = body info, 1 = goals & preferences
  final bool showErrors;

  // Raw text, so the fields keep exactly what the user typed
  final String age, height, weight, targetWeight;
  final Gender? gender;
  final FitnessGoal? goal;
  final ActivityLevel? activityLevel;
  final DietType dietType;
  final List<String> allergies, dislikedFoods, dietaryRestrictions;

  const PersonalizationState({
    this.status = PersonalizationStatus.loading,
    this.step = 0,
    this.showErrors = false,
    this.age = '',
    this.height = '',
    this.weight = '',
    this.targetWeight = '',
    this.gender,
    this.goal,
    this.activityLevel,
    this.dietType = DietType.none,
    this.allergies = const [],
    this.dislikedFoods = const [],
    this.dietaryRestrictions = const [],
  });

  // ---- parsed values ----
  int? get ageValue => int.tryParse(age.trim());
  num? get heightValue => num.tryParse(height.trim().replaceAll(',', '.'));
  num? get weightValue => num.tryParse(weight.trim().replaceAll(',', '.'));
  num? get targetValue =>
      num.tryParse(targetWeight.trim().replaceAll(',', '.'));

  // ---- validation ----
  bool get ageValid => ageValue != null && ageValue! >= 10 && ageValue! <= 100;
  bool get heightValid =>
      heightValue != null && heightValue! >= 100 && heightValue! <= 250;
  bool get weightValid =>
      weightValue != null && weightValue! >= 25 && weightValue! <= 300;

  /// Target weight is required only for lose / gain.
  bool get targetNeeded =>
      goal == FitnessGoal.loseWeight || goal == FitnessGoal.gainWeight;

  bool get _targetInRange =>
      targetValue != null && targetValue! >= 25 && targetValue! <= 300;

  bool get targetValid =>
      targetNeeded ? _targetInRange : (targetWeight.trim().isEmpty || _targetInRange);

  bool get step1Valid =>
      gender != null && ageValid && heightValid && weightValid;
  bool get step2Valid => goal != null && activityLevel != null && targetValid;

  PersonalizationState copyWith({
    PersonalizationStatus? status,
    int? step,
    bool? showErrors,
    String? age,
    String? height,
    String? weight,
    String? targetWeight,
    Gender? gender,
    FitnessGoal? goal,
    ActivityLevel? activityLevel,
    DietType? dietType,
    List<String>? allergies,
    List<String>? dislikedFoods,
    List<String>? dietaryRestrictions,
  }) {
    return PersonalizationState(
      status: status ?? this.status,
      step: step ?? this.step,
      showErrors: showErrors ?? this.showErrors,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      targetWeight: targetWeight ?? this.targetWeight,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      activityLevel: activityLevel ?? this.activityLevel,
      dietType: dietType ?? this.dietType,
      allergies: allergies ?? this.allergies,
      dislikedFoods: dislikedFoods ?? this.dislikedFoods,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
    );
  }
}