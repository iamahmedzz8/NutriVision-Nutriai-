
import '../../domain/entities/personalization_profile.dart';

enum PersonalizationStatus {
  loading,
  loadFailed,
  editing,
  saving,
  saveFailed,
  completed,
}

class PersonalizationState {
  final PersonalizationStatus status;
  final int step;
  final bool showErrors;

  final String age, height, weight, targetWeight;
  final Gender? gender;
  final FitnessGoal? goal;
  final ActivityLevel? activityLevel;
  final DietType dietType;

  final List<String> allergies;
  final List<String> dislikedFoods;
  final List<String> dietaryRestrictions;

  // Optional automatic nutrition goals.
  final bool confirmedGeneralAdultUse;
  final String dailyWater;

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
    this.confirmedGeneralAdultUse = false,
    this.dailyWater = '',
  });

  // ==============================
  // Parsed values
  // ==============================

  int? get ageValue => int.tryParse(age.trim());

  num? get heightValue =>
      num.tryParse(height.trim().replaceAll(',', '.'));

  num? get weightValue =>
      num.tryParse(weight.trim().replaceAll(',', '.'));

  num? get targetValue =>
      num.tryParse(
        targetWeight.trim().replaceAll(',', '.'),
      );

  double? get dailyWaterValue {
    var value = dailyWater.trim();

    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';

    for (var i = 0; i < 10; i++) {
      value = value
          .replaceAll(arabicDigits[i], '$i')
          .replaceAll(persianDigits[i], '$i');
    }

    value = value
        .replaceAll('٫', '.')
        .replaceAll(',', '.');

    return double.tryParse(value);
  }

  int? get dailyWaterMl {
    final value = dailyWaterValue;

    if (value == null ||
        !value.isFinite ||
        value < 0.5 ||
        value > 4) {
      return null;
    }

    return (value * 1000).round();
  }

  // ==============================
  // Existing validation
  // ==============================

  bool get ageValid =>
      ageValue != null &&
          ageValue! >= 10 &&
          ageValue! <= 100;

  bool get heightValid =>
      heightValue != null &&
          heightValue! >= 100 &&
          heightValue! <= 250;

  bool get weightValid =>
      weightValue != null &&
          weightValue! >= 25 &&
          weightValue! <= 300;

  bool get targetNeeded =>
      goal == FitnessGoal.loseWeight ||
          goal == FitnessGoal.gainWeight;

  bool get _targetInRange =>
      targetValue != null &&
          targetValue! >= 25 &&
          targetValue! <= 300;

  bool get targetValid =>
      targetNeeded
          ? _targetInRange
          : (
          targetWeight.trim().isEmpty ||
              _targetInRange
      );

  bool get step1Valid =>
      gender != null &&
          ageValid &&
          heightValid &&
          weightValid;

  // ==============================
  // Automatic nutrition goals
  // ==============================

  bool get automaticGoalsAvailable {
    final parsedAge = ageValue;
    final parsedWeight = weightValue;
    final parsedHeight = heightValue;

    if (!step1Valid ||
        parsedAge == null ||
        parsedWeight == null ||
        parsedHeight == null ||
        parsedAge < 19 ||
        parsedAge > 78 ||
        goal != FitnessGoal.maintainWeight ||
        activityLevel == null ||
        dietType == DietType.keto ||
        dietType == DietType.lowCarb ||
        !targetValid) {
      return false;
    }

    final heightMeters = parsedHeight / 100;

    final bmi =
        parsedWeight / (heightMeters * heightMeters);

    final target = targetValue ?? parsedWeight;

    final targetBmi =
        target / (heightMeters * heightMeters);

    return bmi.isFinite &&
        targetBmi.isFinite &&
        bmi >= 18.5 &&
        targetBmi >= 18.5;
  }

  bool get automaticGoalsEnabled =>
      automaticGoalsAvailable &&
          confirmedGeneralAdultUse;

  bool get dailyWaterValid =>
      !automaticGoalsEnabled || dailyWaterMl != null;

  bool get step2Valid =>
      goal != null &&
          activityLevel != null &&
          targetValid &&
          dailyWaterValid;

  // ==============================
  // Copy state
  // ==============================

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
    bool? confirmedGeneralAdultUse,
    String? dailyWater,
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
      activityLevel:
      activityLevel ?? this.activityLevel,
      dietType: dietType ?? this.dietType,
      allergies: allergies ?? this.allergies,
      dislikedFoods:
      dislikedFoods ?? this.dislikedFoods,
      dietaryRestrictions:
      dietaryRestrictions ??
          this.dietaryRestrictions,
      confirmedGeneralAdultUse:
      confirmedGeneralAdultUse ??
          this.confirmedGeneralAdultUse,
      dailyWater: dailyWater ?? this.dailyWater,
    );
  }
}
