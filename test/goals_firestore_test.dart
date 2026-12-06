
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:nutrivision/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;
  late GoalsRepositoryImpl repository;

  const uid = 'goals_test_user';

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
  });

  group('Goals Firestore Integration', () {
    test('returns null when goals do not exist', () async {
      expect(await repository.getGoals(), isNull);
    });

    test('creates initial goals when missing', () async {
      final created = await repository
          .createGoalsIfMissing(initialGoals);

      expect(created, isTrue);

      final saved = await repository.getGoals();

      expect(saved, isNotNull);
      expect(saved!.dailyCalories, 2200);
      expect(saved.dailyProteinGrams, 140);
      expect(saved.dailyCarbsGrams, 250);
      expect(saved.dailyFatGrams, 70);
      expect(saved.dailyWaterMl, 2500);
      expect(saved.targetWeightKg, 75);
      expect(saved.goalType, 'maintainWeight');
    });

    test('stores goals in the correct user document', () async {
      await repository.createGoalsIfMissing(initialGoals);

      final document = await firestore
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc('current')
          .get();

      expect(document.exists, isTrue);
      expect(document.data()!['dailyCalories'], 2200);
      expect(document.data()!['updatedAt'], isNotNull);
    });

    test('does not overwrite existing goals', () async {
      await repository.createGoalsIfMissing(initialGoals);

      final differentGoals = initialGoals.copyWith(
        dailyCalories: 2800,
        dailyProteinGrams: 180,
      );

      final created = await repository
          .createGoalsIfMissing(differentGoals);

      expect(created, isFalse);

      final saved = await repository.getGoals();

      expect(saved!.dailyCalories, 2200);
      expect(saved.dailyProteinGrams, 140);
    });

    test('preserves manually updated goals', () async {
      await repository.createGoalsIfMissing(initialGoals);

      await repository.saveGoals(
        initialGoals.copyWith(
          dailyCalories: 2400,
          dailyWaterMl: 3000,
        ),
      );

      final created = await repository
          .createGoalsIfMissing(initialGoals);

      expect(created, isFalse);

      final saved = await repository.getGoals();

      expect(saved!.dailyCalories, 2400);
      expect(saved.dailyWaterMl, 3000);
    });

    test('watchGoals emits saved and updated goals', () async {
      await repository.saveGoals(initialGoals);

      final expectation = expectLater(
        repository.watchGoals().take(2).map(
              (goals) => goals?.dailyCalories,
        ),
        emitsInOrder([2200, 2500]),
      );

      await Future<void>.delayed(Duration.zero);

      await repository.saveGoals(
        initialGoals.copyWith(dailyCalories: 2500),
      );

      await expectation;
    });

    test('keeps different user goals isolated', () async {
      await repository.saveGoals(initialGoals);

      final secondAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'second_user'),
      );

      final secondRepository = GoalsRepositoryImpl(
        remoteDataSource: GoalsRemoteDataSource(
          firestore: firestore,
          auth: secondAuth,
        ),
      );

      expect(await secondRepository.getGoals(), isNull);

      await secondRepository.createGoalsIfMissing(
        initialGoals.copyWith(dailyCalories: 2800),
      );

      final firstUserGoals = await repository.getGoals();
      final secondUserGoals =
      await secondRepository.getGoals();

      expect(firstUserGoals!.dailyCalories, 2200);
      expect(secondUserGoals!.dailyCalories, 2800);
    });

    test('rejects reading goals after sign out', () async {
      await auth.signOut();

      await expectLater(
        repository.getGoals(),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects saving goals after sign out', () async {
      await auth.signOut();

      await expectLater(
        repository.saveGoals(initialGoals),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects creating goals after sign out', () async {
      await auth.signOut();

      await expectLater(
        repository.createGoalsIfMissing(initialGoals),
        throwsA(isA<StateError>()),
      );
    });
  });
}
