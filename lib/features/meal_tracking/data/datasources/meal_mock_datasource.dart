import 'dart:async';

import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

class MealMockDataSource {
  static const String defaultMealId = 'meal_grilled_chicken_bowl';

  final FoodMockDataSource foodDataSource;
  final StreamController<MealEntity> _mealUpdates =
      StreamController<MealEntity>.broadcast();

  Map<String, MealEntity>? _meals;

  MealMockDataSource({required this.foodDataSource});

  Future<Map<String, MealEntity>> _ensureSeeded() async {
    if (_meals != null) return _meals!;

    final chicken = await foodDataSource.getFoodById('food_chicken_breast');
    final rice = await foodDataSource.getFoodById('food_white_rice');
    final salad = await foodDataSource.getFoodById('food_salad');
    final oatmeal = await foodDataSource.getFoodById('food_protein_oatmeal');
    final banana = await foodDataSource.getFoodById('food_banana');

    final seeded = <String, MealEntity>{};

    if (chicken != null && rice != null && salad != null) {
      seeded[defaultMealId] = MealEntity(
        id: defaultMealId,
        name: 'Grilled Chicken Bowl',
        mealType: 'Lunch',
        timeLabel: '1:30 PM',
        emoji: '🍗',
        items: [
          MealFoodItemEntity(food: chicken, servingGrams: 200),
          MealFoodItemEntity(food: rice, servingGrams: 150),
          MealFoodItemEntity(food: salad, servingGrams: 120),
        ],
      );
    }

    if (oatmeal != null && banana != null) {
      seeded['meal_protein_oatmeal_breakfast'] = MealEntity(
        id: 'meal_protein_oatmeal_breakfast',
        name: 'Protein Oatmeal Bowl',
        mealType: 'Breakfast',
        timeLabel: '8:15 AM',
        emoji: '🥣',
        items: [
          MealFoodItemEntity(food: oatmeal, servingGrams: 250),
          MealFoodItemEntity(food: banana, servingGrams: 118),
        ],
      );
    }

    _meals = seeded;
    return _meals!;
  }

  Stream<MealEntity> watchMeal(String mealId) {
    return _mealUpdates.stream.where((meal) => meal.id == mealId);
  }

  Future<MealEntity?> getMealById(String mealId) async {
    final meals = await _ensureSeeded();
    return meals[mealId];
  }

  Future<List<MealEntity>> getMeals() async {
    final meals = await _ensureSeeded();
    return meals.values.toList();
  }

  Future<MealEntity> addFoodToMeal({
    required String mealId,
    required FoodItemEntity food,
    required double servingGrams,
  }) async {
    final meals = await _ensureSeeded();
    final meal = meals[mealId] ?? meals.values.first;
    final updatedItems = List<MealFoodItemEntity>.from(meal.items);

    final existingIndex = updatedItems.indexWhere(
      (item) => item.food.id == food.id,
    );
    if (existingIndex >= 0) {
      final existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = existing.copyWith(
        servingGrams: existing.servingGrams + servingGrams,
      );
    } else {
      updatedItems.add(
        MealFoodItemEntity(food: food, servingGrams: servingGrams),
      );
    }

    final updatedMeal = meal.copyWith(items: updatedItems);
    meals[updatedMeal.id] = updatedMeal;
    _mealUpdates.add(updatedMeal);
    return updatedMeal;
  }

  Future<MealEntity> removeFoodFromMeal({
    required String mealId,
    required String foodId,
  }) async {
    final meals = await _ensureSeeded();
    final meal = meals[mealId] ?? meals.values.first;
    final updatedItems = meal.items
        .where((item) => item.food.id != foodId)
        .toList();

    final updatedMeal = meal.copyWith(items: updatedItems);
    meals[updatedMeal.id] = updatedMeal;
    _mealUpdates.add(updatedMeal);
    return updatedMeal;
  }

  Future<MealEntity> updateMealInfo({
    required String mealId,
    required String name,
    required String mealType,
    required String timeLabel,
  }) async {
    final meals = await _ensureSeeded();
    final meal = meals[mealId] ?? meals.values.first;
    final updatedMeal = meal.copyWith(
      name: name,
      mealType: mealType,
      timeLabel: timeLabel,
    );
    meals[updatedMeal.id] = updatedMeal;
    _mealUpdates.add(updatedMeal);
    return updatedMeal;
  }

  Future<MealEntity> scaleMealServings({
    required String mealId,
    required double multiplier,
  }) async {
    final meals = await _ensureSeeded();
    final meal = meals[mealId] ?? meals.values.first;
    final scaledItems = meal.items.map((item) {
      final newGrams = (item.servingGrams * multiplier).clamp(10, 2000);
      return item.copyWith(servingGrams: newGrams.toDouble());
    }).toList();

    final updatedMeal = meal.copyWith(items: scaledItems);
    meals[updatedMeal.id] = updatedMeal;
    _mealUpdates.add(updatedMeal);
    return updatedMeal;
  }

  // Words ignored when matching an ingredient text to a known food.
  static const Set<String> _ignoredWords = {
    'in', 'water', 'cooked', 'baked', 'steamed', 'boiled', 'grilled',
    'raw', 'fresh', 'a', 'of',
  };

  // Splits "200g Chicken breast" into (200, "Chicken breast").
  // Returns null grams when the text has no gram quantity (e.g. "1 Lemon, juiced").
  static ({double? grams, String name}) _parseIngredient(String text) {
    final match = RegExp(
      r'^\s*(\d+(?:\.\d+)?)\s*g\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(text);

    if (match == null) return (grams: null, name: text.trim());

    return (
      grams: double.tryParse(match.group(1)!),
      name: match.group(2)!.trim(),
    );
  }

  static Set<String> _words(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.isNotEmpty && !_ignoredWords.contains(w))
        .toSet();
  }

  // Finds the known food for an ingredient name. Exact word match first,
  // then one name containing the other. Returns null when nothing matches.
  static FoodItemEntity? _matchFood(
    String ingredientName,
    List<FoodItemEntity> foods,
  ) {
    final wanted = _words(ingredientName);
    if (wanted.isEmpty) return null;

    for (final food in foods) {
      final words = _words(food.name);
      if (words.length == wanted.length && words.containsAll(wanted)) {
        return food;
      }
    }

    for (final food in foods) {
      final words = _words(food.name);
      if (words.isEmpty) continue;
      if (words.containsAll(wanted) || wanted.containsAll(words)) {
        return food;
      }
    }

    return null;
  }

  /// Builds the planned meal from the recipe's real ingredients.
  /// - "<n>g Name" ingredients that match a known food become items with
  ///   that food's own nutrition data and the stated grams.
  /// - Ingredients without a gram quantity or without a matching food are
  ///   skipped (their nutrition is unknown; nothing is invented).
  /// - If nothing can be mapped, a single item is built from the recipe's own
  ///   calories and protein (carbs and fat are unknown and stored as 0).
  Future<MealEntity> addRecipeToMealPlan(RecipeEntity recipe) async {
    final meals = await _ensureSeeded();
    final knownFoods = List<FoodItemEntity>.from(
      await foodDataSource.getAllFoods(),
    );

    final gramsByFoodId = <String, double>{};
    final foodsById = <String, FoodItemEntity>{};

    for (final text in recipe.ingredients) {
      final parsed = _parseIngredient(text);
      final grams = parsed.grams;
      if (grams == null || grams <= 0) continue;

      final food = _matchFood(parsed.name, knownFoods);
      if (food == null) continue;

      foodsById[food.id] = food;
      gramsByFoodId[food.id] = (gramsByFoodId[food.id] ?? 0) + grams;
    }

    final items = <MealFoodItemEntity>[
      for (final entry in gramsByFoodId.entries)
        MealFoodItemEntity(
          food: foodsById[entry.key]!,
          servingGrams: entry.value,
        ),
    ];

    if (items.isEmpty) {
      items.add(
        MealFoodItemEntity(
          food: FoodItemEntity(
            id: 'recipe_${recipe.id}',
            name: recipe.title,
            preparation: '',
            emoji: recipe.emoji,
            category: 'Recipe',
            servingLabel: '100 g',
            defaultServingGrams: 100,
            caloriesPer100g: recipe.calories.toDouble(),
            proteinPer100g: recipe.proteinGrams.toDouble(),
            carbsPer100g: 0,
            fatPer100g: 0,
            source: FoodSource.manual,
          ),
          servingGrams: 100,
        ),
      );
    }

    final mealId = 'meal_plan_${recipe.id}';
    final plannedMeal = MealEntity(
      id: mealId,
      name: recipe.title,
      mealType: 'Planned Meal',
      timeLabel: 'Today',
      emoji: recipe.emoji,
      items: items,
    );
    meals[mealId] = plannedMeal;
    _mealUpdates.add(plannedMeal);
    return plannedMeal;
  }

  /// Planned meals live in the same map as the seeded meals, with the same
  /// "Planned Meal" / "Today" convention as addRecipeToMealPlan. A Firestore
  /// datasource can implement the same method later; the cubit only calls the
  /// use case, so nothing above this layer changes.
  Future<MealEntity> addPlannedMeal({
    required String id,
    required String name,
    required String mealType,
    required String emoji,
    required List<MealFoodItemEntity> items,
  }) async {
    final meals = await _ensureSeeded();

    final plannedMeal = MealEntity(
      id: id,
      name: name,
      mealType: mealType,
      timeLabel: 'Today',
      emoji: emoji,
      items: items,
      createdAt: DateTime.now(),
    );

    meals[id] = plannedMeal;
    _mealUpdates.add(plannedMeal);
    return plannedMeal;
  }
}
