
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/personalization_profile.dart';
import '../../domain/usecases/get_personalization.dart';
import '../../domain/usecases/save_personalization.dart';
import 'personalization_state.dart';

class PersonalizationCubit
    extends Cubit<PersonalizationState> {
  final GetPersonalization _get;
  final SavePersonalization _save;

  int _requestVersion = 0;

  bool _isLoading = false;

  PersonalizationCubit(this._get, this._save)
      : super(const PersonalizationState());

  bool _isActive(int version) =>
      !isClosed && version == _requestVersion;

  // ==============================
  // Load profile
  // ==============================


  Future<void> load() async {
    if (isClosed ||
        _isLoading ||
        state.status == PersonalizationStatus.saving) {
      return;
    }

    _isLoading = true;

    final version = ++_requestVersion;

    emit(
      state.copyWith(
        status: PersonalizationStatus.loading,
      ),
    );

    try {
      final profile = await _get();

      if (!_isActive(version)) return;

      emit(
        state.copyWith(
          status: profile != null
              ? PersonalizationStatus.completed
              : PersonalizationStatus.editing,
        ),
      );
    } catch (_) {
      if (!_isActive(version)) return;

      emit(
        state.copyWith(
          status: PersonalizationStatus.loadFailed,
        ),
      );
    } finally {
      _isLoading = false;
    }
  }


  // ==============================
  // Field setters
  // ==============================

  void setGender(Gender v) =>
      emit(state.copyWith(gender: v));

  void setAge(String v) =>
      emit(state.copyWith(age: v));

  void setHeight(String v) =>
      emit(state.copyWith(height: v));

  void setWeight(String v) =>
      emit(state.copyWith(weight: v));

  void setTargetWeight(String v) =>
      emit(state.copyWith(targetWeight: v));

  void setGoal(FitnessGoal v) =>
      emit(state.copyWith(goal: v));

  void setActivity(ActivityLevel v) =>
      emit(state.copyWith(activityLevel: v));

  void setDiet(DietType v) =>
      emit(state.copyWith(dietType: v));

  List<String> _toggle(
      List<String> list,
      String item,
      ) =>
      list.contains(item)
          ? (List.of(list)..remove(item))
          : (List.of(list)..add(item));

  void toggleAllergy(String v) =>
      emit(
        state.copyWith(
          allergies: _toggle(state.allergies, v),
        ),
      );

  void toggleDisliked(String v) =>
      emit(
        state.copyWith(
          dislikedFoods: _toggle(
            state.dislikedFoods,
            v,
          ),
        ),
      );

  void toggleRestriction(String v) =>
      emit(
        state.copyWith(
          dietaryRestrictions: _toggle(
            state.dietaryRestrictions,
            v,
          ),
        ),
      );

  void clearAllergies() =>
      emit(state.copyWith(allergies: const []));

  void clearDisliked() =>
      emit(state.copyWith(dislikedFoods: const []));

  void clearRestrictions() =>
      emit(
        state.copyWith(
          dietaryRestrictions: const [],
        ),
      );

  // ==============================
  // Step navigation
  // ==============================

  void next() {
    if (!state.step1Valid) {
      emit(state.copyWith(showErrors: true));
      return;
    }

    emit(
      state.copyWith(
        step: 1,
        showErrors: false,
      ),
    );
  }

  void back() =>
      emit(
        state.copyWith(
          step: 0,
          showErrors: false,
        ),
      );

  // ==============================
  // Save profile
  // ==============================

  Future<void> submit() async {
    if (isClosed ||
        state.status == PersonalizationStatus.saving ||
        state.status == PersonalizationStatus.loading ||
        state.status == PersonalizationStatus.completed) {
      return;
    }

    if (!state.step1Valid || !state.step2Valid) {
      emit(state.copyWith(showErrors: true));
      return;
    }

    final version = ++_requestVersion;

    final profile = PersonalizationProfile(
      gender: state.gender!,
      age: state.ageValue!,
      heightCm: state.heightValue!,
      weightKg: state.weightValue!,
      targetWeightKg:
      state.targetWeight.trim().isEmpty
          ? null
          : state.targetValue,
      goal: state.goal!,
      activityLevel: state.activityLevel!,
      dietType: state.dietType,
      allergies: List.unmodifiable(
        state.allergies,
      ),
      dislikedFoods: List.unmodifiable(
        state.dislikedFoods,
      ),
      dietaryRestrictions: List.unmodifiable(
        state.dietaryRestrictions,
      ),
      onboardingCompleted: true,
    );

    emit(
      state.copyWith(
        status: PersonalizationStatus.saving,
      ),
    );

    try {
      await _save(profile);

      if (!_isActive(version)) return;

      emit(
        state.copyWith(
          status: PersonalizationStatus.completed,
        ),
      );
    } catch (_) {
      if (!_isActive(version)) return;

      emit(
        state.copyWith(
          status: PersonalizationStatus.saveFailed,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _requestVersion++;
    return super.close();
  }
}
