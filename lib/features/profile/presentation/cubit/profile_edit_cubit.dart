import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';

class ProfileEditState {
  final bool saving;
  final String? error;
  const ProfileEditState({this.saving = false, this.error});
}

class ProfileEditCubit extends Cubit<ProfileEditState> {
  final ProfileRepository repository;
  final User user;

  ProfileEditCubit({required this.repository, required this.user})
    : super(const ProfileEditState());

  Future<bool> save(String name, List<String> dietaryPreferences) async {
    if (state.saving) return false;
    emit(const ProfileEditState(saving: true));
    try {
      await repository.updateProfile(
        user,
        name: name,
        dietaryPreferences: dietaryPreferences,
      );
      emit(const ProfileEditState());
      return true;
    } catch (_) {
      emit(const ProfileEditState(error: 'saveFailed'));
      return false;
    }
  }
}
