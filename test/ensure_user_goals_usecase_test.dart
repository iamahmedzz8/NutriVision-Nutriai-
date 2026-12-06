
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/domain/usecases/ensure_user_goals_usecase.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;
  late GoalsRepositoryImpl repository;
  late EnsureUserGoalsUsecase usecase;

  const uid = 'initial_goals_user';

  const initialGoals = UserGoalsEntity(
    dailyCalories: 2200,
    dailyProteinGrams: 140,
    dailyCarbsGrams: 250,
    dailyFatGrams: 70,
    dailyWaterMl: 2500,
    targetWeightKg: 75,
    goalType: 'maintainWeight',
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();

    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid),
    );

    repository = GoalsRepositoryImpl(
      remoteDataSource: GoalsRemoteDataSource(
        firestore: firestore,
        auth: auth,
      ),
    );

    usecase = EnsureUserGoalsUsecase(repository);
  });

  group('EnsureUserGoalsUsecase', () {
    test('creates initial goals for the expected user', () async {
      final created = await usecase(
        initialGoals,
        expectedUid: uid,
      );

      expect(created, isTrue);

      final saved = await repository.getGoals();

      expect(saved, isNotNull);
      expect(saved!.dailyCalories, 2200);
      expect(saved.targetWeightKg, 75);
    });

    test('preserves existing user goals', () async {
      await repository.saveGoals(
        initialGoals.copyWith(
          dailyCalories: 2800,
          dailyProteinGrams: 180,
        ),
      );

      final created = await usecase(
        initialGoals,
        expectedUid: uid,
      );

      expect(created, isFalse);

      final saved = await repository.getGoals();

      expect(saved!.dailyCalories, 2800);
      expect(saved.dailyProteinGrams, 180);
    });

    test('repeated initialization is idempotent', () async {
      expect(
        await usecase(
          initialGoals,
          expectedUid: uid,
        ),
        isTrue,
      );

      expect(
        await usecase(
          initialGoals,
          expectedUid: uid,
        ),
        isFalse,
      );
    });

    test('rejects an unexpected user UID', () async {
      await expectLater(
        usecase(
          initialGoals,
          expectedUid: 'different_user',
        ),
        throwsA(isA<StateError>()),
      );

      expect(await repository.getGoals(), isNull);
    });

    test('rejects initialization after sign out', () async {
      await auth.signOut();

      await expectLater(
        usecase(
          initialGoals,
          expectedUid: uid,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects zero calorie target', () async {
      await expectLater(
        usecase(
          initialGoals.copyWith(dailyCalories: 0),
          expectedUid: uid,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(await repository.getGoals(), isNull);
    });

    test('rejects negative protein target', () async {
      await expectLater(
        usecase(
          initialGoals.copyWith(
            dailyProteinGrams: -10,
          ),
          expectedUid: uid,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(await repository.getGoals(), isNull);
    });

    test('rejects invalid water target', () async {
      await expectLater(
        usecase(
          initialGoals.copyWith(dailyWaterMl: 0),
          expectedUid: uid,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects non-finite target weight', () async {
      await expectLater(
        usecase(
          initialGoals.copyWith(
            targetWeightKg: double.nan,
          ),
          expectedUid: uid,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects unsupported fitness goal', () async {
      await expectLater(
        usecase(
          initialGoals.copyWith(
            goalType: 'invalid_goal',
          ),
          expectedUid: uid,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
