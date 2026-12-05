import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/features/home/presentation/screens/home_screen.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class _TestUser extends Fake implements User {
  @override
  String get uid => 'test-user';

  @override
  String? get displayName => null;

  @override
  String? get email => 'asmaa@example.com';
}

class _ProfileRepository extends ProfileRepository {
  _ProfileRepository({required this.user, required this.profile})
    : super.guest();

  final User? user;
  final UserProfile? profile;

  @override
  User? get currentUser => user;

  @override
  Stream<User?> get users => Stream.value(user);

  @override
  Stream<UserProfile> watchProfile(User user) => Stream.value(profile!);
}

void main() {
  setUp(() async => sl.reset());
  tearDown(() async => sl.reset());

  testWidgets('home greets a signed-in user by their profile name', (
    tester,
  ) async {
    final user = _TestUser();
    sl.registerSingleton<ProfileRepository>(
      _ProfileRepository(
        user: user,
        profile: const UserProfile(
          uid: 'test-user',
          name: 'Asmaa Ahmed',
          email: 'asmaa@example.com',
        ),
      ),
    );

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Asmaa Ahmed'), findsOneWidget);
  });

  testWidgets('home does not show a hard-coded name to guests', (tester) async {
    sl.registerSingleton<ProfileRepository>(
      _ProfileRepository(user: null, profile: null),
    );

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Ahmed'), findsNothing);
  });
}

Widget _buildApp() {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const HomeScreen(),
  );
}
