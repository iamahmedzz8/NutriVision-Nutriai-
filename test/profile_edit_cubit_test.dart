import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/features/profile/presentation/cubit/profile_edit_cubit.dart';

class _User extends Fake implements User {
  @override
  String get uid => 'user-a';
}

class _Repository extends ProfileRepository {
  _Repository() : super.guest();

  String? savedName;
  bool fail = false;

  @override
  Future<void> updateProfile(
    User user, {
    required String name,
    required List<String> dietaryPreferences,
  }) async {
    if (fail) throw StateError('offline');
    savedName = name;
  }
}

void main() {
  test('edit cubit reports success and preserves save error', () async {
    final repository = _Repository();
    final cubit = ProfileEditCubit(repository: repository, user: _User());
    expect(await cubit.save('Asmaa', const ['Vegetarian']), isTrue);
    expect(repository.savedName, 'Asmaa');
    expect(cubit.state.saving, isFalse);

    repository.fail = true;
    expect(await cubit.save('Other', const []), isFalse);
    expect(cubit.state.error, 'saveFailed');
    expect(repository.savedName, 'Asmaa');
    await cubit.close();
  });
}
