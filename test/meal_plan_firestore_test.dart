
import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/features/ai/data/datasources/meal_plan_remote_datasource.dart';
import 'package:nutrivision/features/ai/data/repositories/meal_plan_repository_impl.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/repositories/meal_repository_impl.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

const testRecipe = RecipeEntity(
  id: 'test_recipe_chicken',
  title: 'Chicken Salad',
  description: 'Healthy high-protein salad',
  emoji: '🥗',
  isAiGenerated: true,
  rating: 4.5,
  calories: 350,
  proteinGrams: 30,
  carbsGrams: 35,
  fatGrams: 10,
  prepTimeLabel: '20 min',
  difficulty: 'Easy',
  ingredients: [
    '150g chicken breast',
    '100g vegetables',
  ],
  steps: [
    'Grill chicken',
    'Mix vegetables',
    'Serve',
  ],
);

MealPlanEntity buildPlan({
  String id = 'test_plan_1',
  String title = 'Healthy Daily Plan',
}) {
  return MealPlanEntity(
    id: id,
    title: title,
    createdAt: DateTime.utc(2026, 12, 5),
    days: [
      PlannedDay(
        dayNumber: 1,
        meals: [
          PlannedMeal(
            type: 'lunch',
            foods: [
              PlannedFood(
                name: 'Chicken Breast',
                grams: 200,
                calories: 330,
                proteinGrams: 62,
                carbsGrams: 0,
                fatGrams: 7.2,
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userA = 'plan_user_a';
  const userB = 'plan_user_b';

  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;
  late MealMockDataSource mockMeals;
  late MealPlanRemoteDataSource plansRemote;
  late MealPlanRepositoryImpl plansRepository;
  late MealRepositoryImpl mealsRepository;

  setUp(() {
    firestore = FakeFirebaseFirestore();

    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(
        uid: userA,
        email: 'usera@example.com',
      ),
    );

    mockMeals = MealMockDataSource(
      foodDataSource: FoodMockDataSource(),
    );

    plansRemote = MealPlanRemoteDataSource(
      firestore: firestore,
      auth: auth,
    );

    plansRepository = MealPlanRepositoryImpl(
      remote: plansRemote,
      localMeals: mockMeals,
    );

    mealsRepository = MealRepositoryImpl(
      mockDataSource: mockMeals,
      remote: MealFirestoreDataSource(
        firestore: firestore,
        auth: auth,
      ),
      plannedRecipesRemote: plansRemote,
    );
  });

  group('AI Meal Plan Storage', () {
    test('saves plan under authenticated UID',
            () async {
          final plan = buildPlan();

          final savedCount =
          await plansRepository.savePlan(plan);

          expect(savedCount, 1);

          final document = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .doc(plan.id)
              .get();

          expect(document.exists, isTrue);

          final data = document.data()!;

          expect(data['kind'], 'plan');
          expect(data['schemaVersion'], 1);
          expect(data['name'], plan.title);
          expect(data['createdAt'], isNotNull);
          expect(data['updatedAt'], isNotNull);
        });

    test('restores plan nutrition and quantities',
            () async {
          await plansRepository.savePlan(buildPlan());

          final plans =
          await plansRepository.getSavedPlans();

          expect(plans, hasLength(1));

          final food = plans.single.days.single
              .meals.single.foods.single;

          expect(food.name, 'Chicken Breast');
          expect(food.grams, 200);
          expect(food.calories, 330);
          expect(food.proteinGrams, 62);
          expect(food.carbsGrams, 0);
          expect(food.fatGrams, 7.2);
        });

    test('saving same plan updates existing document',
            () async {
          await plansRepository.savePlan(buildPlan());

          await plansRepository.savePlan(
            buildPlan(title: 'Updated Plan'),
          );

          final plans =
          await plansRepository.getSavedPlans();

          expect(plans, hasLength(1));
          expect(plans.single.title, 'Updated Plan');
        });

    test('saving plan does not create consumed meals',
            () async {
          await plansRepository.savePlan(buildPlan());

          expect(
            await mealsRepository.getMeals(),
            isEmpty,
          );

          final now = DateTime.now();

          final meals =
          await mealsRepository.getMealsByDateRange(
            now.subtract(const Duration(days: 30)),
            now.add(const Duration(days: 30)),
          );

          expect(meals, isEmpty);

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meals')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('legacy plan without kind remains readable',
            () async {
          await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .doc('legacy_plan')
              .set({
            'name': 'Legacy Plan',
            'days': [],
          });

          final plans =
          await plansRepository.getSavedPlans();

          expect(plans, hasLength(1));
          expect(plans.single.id, 'legacy_plan');
          expect(plans.single.title, 'Legacy Plan');
        });

    test('rejects reserved recipe document IDs',
            () async {
          await expectLater(
            plansRepository.savePlan(
              buildPlan(id: 'recipe_reserved'),
            ),
            throwsArgumentError,
          );
        });
  });

  group('Planned Recipe Storage', () {
    test('saves original recipe fields in Firestore',
            () async {
          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          final encodedId = base64Url
              .encode(utf8.encode(testRecipe.id))
              .replaceAll('=', '');

          final document = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .doc('recipe_$encodedId')
              .get();

          expect(document.exists, isTrue);

          final data = document.data()!;

          expect(data['kind'], 'recipe');
          expect(data['recipeId'], testRecipe.id);
          expect(data['name'], testRecipe.title);
          expect(data['description'], testRecipe.description);
          expect(data['calories'], 350);
          expect(data['proteinGrams'], 30);
          expect(data['carbsGrams'], 35);
          expect(data['fatGrams'], 10);
          expect(data['ingredients'], testRecipe.ingredients);
          expect(data['steps'], testRecipe.steps);
          expect(data['createdAt'], isNotNull);
          expect(data['updatedAt'], isNotNull);
        });

    test('saving same recipe does not duplicate it',
            () async {
          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .get();

          expect(documents.docs, hasLength(1));
        });

    test('planned recipe is not a consumed meal',
            () async {
          final result =
          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          expect(result.name, testRecipe.title);
          expect(result.loggedAt, isNull);

          expect(
            await mealsRepository.getMeals(),
            isEmpty,
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meals')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('saved plans exclude recipe documents',
            () async {
          await plansRepository.savePlan(buildPlan());

          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          final plans =
          await plansRepository.getSavedPlans();

          expect(plans, hasLength(1));
          expect(plans.single.id, 'test_plan_1');
        });

    test('live recipe does not leak into mock storage',
            () async {
          final result =
          await mealsRepository.addRecipeToMealPlan(
            testRecipe,
          );

          expect(
            await mockMeals.getMealById(result.id),
            isNull,
          );
        });
  });

  group('Plan Account Isolation', () {
    test('second account cannot read first account plans',
            () async {
          await plansRepository.savePlan(buildPlan());

          final secondAuth = MockFirebaseAuth(
            signedIn: true,
            mockUser: MockUser(uid: userB),
          );

          final secondRepository =
          MealPlanRepositoryImpl(
            remote: MealPlanRemoteDataSource(
              firestore: firestore,
              auth: secondAuth,
            ),
            localMeals: mockMeals,
          );

          expect(
            await secondRepository.getSavedPlans(),
            isEmpty,
          );

          expect(
            await plansRepository.getSavedPlans(),
            hasLength(1),
          );
        });

    test('rejects saving to another user UID',
            () async {
          await expectLater(
            plansRemote.savePlan(
              uid: userB,
              plan: buildPlan(),
            ),
            throwsStateError,
          );

          final documents = await firestore
              .collection('users')
              .doc(userB)
              .collection('meal_plans')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('signed-out user cannot save AI plans',
            () async {
          await auth.signOut();

          await expectLater(
            plansRepository.savePlan(buildPlan()),
            throwsStateError,
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('signed-out user cannot save recipes',
            () async {
          await auth.signOut();

          await expectLater(
            mealsRepository.addRecipeToMealPlan(
              testRecipe,
            ),
            throwsStateError,
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('signed-out live mode does not fall back to mock',
            () async {
          final localRepository = MealPlanRepositoryImpl(
            remote: null,
            localMeals: mockMeals,
          );

          await localRepository.savePlan(
            buildPlan(id: 'local_plan'),
          );

          await auth.signOut();

          await expectLater(
            plansRepository.getSavedPlans(),
            throwsStateError,
          );

          expect(
            await localRepository.getSavedPlans(),
            hasLength(1),
          );
        });
  });

  group('Mock Mode Compatibility', () {
    test('mock mode continues saving plans locally',
            () async {
          final localRepository = MealPlanRepositoryImpl(
            remote: null,
            localMeals: mockMeals,
          );

          final count = await localRepository.savePlan(
            buildPlan(),
          );

          expect(count, 1);

          expect(
            await localRepository.getSavedPlans(),
            hasLength(1),
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .get();

          expect(documents.docs, isEmpty);
        });

    test('mock mode continues saving recipes locally',
            () async {
          final localRepository = MealRepositoryImpl(
            mockDataSource: mockMeals,
          );

          final result =
          await localRepository.addRecipeToMealPlan(
            testRecipe,
          );

          expect(
            await mockMeals.getMealById(result.id),
            isNotNull,
          );

          final documents = await firestore
              .collection('users')
              .doc(userA)
              .collection('meal_plans')
              .get();

          expect(documents.docs, isEmpty);
        });
  });
}
