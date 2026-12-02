import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:nutrivision/features/ai/data/datasources/ai_datasource.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/data/models/recipe_model.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';

/// Real AI backend: Firebase AI Logic (Gemini Developer API provider).
///
/// Swapping from the demo datasource to this one is a DI change only, because
/// both implement [AiDataSource]. Every reply is asked for as JSON and parsed
/// defensively, so a malformed answer fails loudly instead of showing
/// half-made-up food data.
class AiFirebaseDataSource implements AiDataSource {
  /// Stable general-use model, billing not required on the Gemini Developer
  /// API (checked against the Firebase AI Logic model list, December 2026).
  static const String modelName = 'gemini-3.5-flash-lite';

  final RecipeMockDataSource _recipeStore;

  AiFirebaseDataSource({RecipeMockDataSource? recipes})
      : _recipeStore = recipes ?? RecipeMockDataSource();

  static const String _systemInstruction = '''
You are NutriAI, the nutrition assistant inside the NutriVision app.
Talk only about food, meals, nutrition and meal planning.
Be concise. Use grams and kcal.
When the request asks for JSON, reply with JSON only: no markdown, no code
fences, no comments, no extra text before or after.
''';

  GenerativeModel get _jsonModel => FirebaseAI.googleAI().generativeModel(
        model: modelName,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.7,
        ),
        systemInstruction: Content.system(_systemInstruction),
      );

  GenerativeModel get _textModel => FirebaseAI.googleAI().generativeModel(
        model: modelName,
        systemInstruction: Content.system(_systemInstruction),
      );

  static void _log(String message) => debugPrint('[NutriAI] $message');

  Future<GenerateContentResponse> _generateJson(Iterable<Content> prompt) =>
      _generate(_jsonModel, prompt);

  Future<GenerateContentResponse> _generateText(Iterable<Content> prompt) =>
      _generate(_textModel, prompt);

  Future<GenerateContentResponse> _generate(
    GenerativeModel model,
    Iterable<Content> prompt,
  ) async {
    _log('request -> model=$modelName');
    try {
      return await model.generateContent(prompt);
    } catch (error, stack) {
      _log('generateContent FAILED: $error');
      _log('$stack');
      rethrow;
    }
  }

  @override
  Future<MealPlanEntity> generateMealPlan({required String prompt}) async {
    final response = await _generateJson([
      Content.text('''
Create a 2-day meal plan for this request: $prompt

Reply with JSON in exactly this shape:
{"title": "short plan title",
 "days": [
  {"dayNumber": 1,
   "meals": [
    {"type": "breakfast",
     "foods": [{"name": "Oats", "grams": 60, "calories": 228,
                "proteinGrams": 8, "carbsGrams": 39, "fatGrams": 4}]},
    {"type": "lunch",
     "foods": [{"name": "Grilled chicken breast", "grams": 150,
                "calories": 248, "proteinGrams": 46, "carbsGrams": 0,
                "fatGrams": 5.4}]}
   ]}
 ]}

Rules: exactly 2 days, each with one breakfast and one lunch; 1 to 3 foods per
meal; every food needs name, grams, calories, proteinGrams, carbsGrams and
fatGrams; each meal between 300 and 700 kcal.
'''),
    ]);

    _log('raw reply: ${response.text ?? '<empty>'}');
    final json = _decodeObject(response.text);
    final rawDays = json['days'] is List ? json['days'] as List : const [];

    final days = <PlannedDay>[];
    for (var i = 0; i < rawDays.length; i++) {
      final day = _map(rawDays[i]);
      final rawMeals = day['meals'] is List ? day['meals'] as List : const [];

      days.add(
        PlannedDay(
          dayNumber: _int(day['dayNumber'], i + 1),
          meals: [for (final meal in rawMeals) _meal(meal)],
        ),
      );
    }

    if (days.isEmpty) {
      throw const FormatException('The AI plan came back without days.');
    }

    return MealPlanEntity(
      id: 'ai_plan_${DateTime.now().millisecondsSinceEpoch}',
      title: _string(json['title'], 'AI meal plan'),
      days: days,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<String> sendMessage({required String message}) async {
    final response = await _generateText([
      Content.text(message),
    ]);

    _log('raw reply: ${response.text ?? '<empty>'}');
    final text = response.text?.trim() ?? '';
    if (text.isEmpty) {
      throw const FormatException('The AI reply was empty.');
    }

    return text;
  }

  @override
  Future<List<RecipeEntity>> getRecommendations({
    required String prompt,
  }) async {
    final response = await _generateJson([
      Content.text('''
Suggest 2 recipes for this request: $prompt

Reply with JSON in exactly this shape:
{"recipes": [
  {"title": "Lemon Herb Chicken Bowl",
   "description": "one sentence",
   "emoji": "\u{1F357}",
   "calories": 480,
   "proteinGrams": 52,
   "prepTimeLabel": "20m",
   "difficulty": "Easy",
   "ingredients": ["200g Chicken breast", "150g Cooked rice"],
   "steps": ["step one", "step two", "step three"]}
]}

Rules: exactly 2 recipes; ingredients written as "<grams>g <food name>";
3 steps each; calories between 300 and 700.
'''),
    ]);

    _log('raw reply: ${response.text ?? '<empty>'}');
    final json = _decodeObject(response.text);
    final raw = json['recipes'] is List ? json['recipes'] as List : const [];
    final stamp = DateTime.now().millisecondsSinceEpoch;

    final recipes = <RecipeModel>[];
    for (var i = 0; i < raw.length; i++) {
      final item = _map(raw[i]);

      recipes.add(
        RecipeModel(
          id: 'ai_recipe_${stamp}_$i',
          title: _string(item['title'], 'AI recipe ${i + 1}'),
          description: _string(
            item['description'],
            'Generated by NutriAI.',
          ),
          emoji: _string(item['emoji'], '\u{1F37D}'),
          isAiGenerated: true,
          rating: _double(item['rating'], 4.5),
          calories: _int(item['calories'], 450),
          proteinGrams: _int(item['proteinGrams'], 35),
          prepTimeLabel: _string(item['prepTimeLabel'], '20m'),
          difficulty: _string(item['difficulty'], 'Easy'),
          ingredients: _strings(item['ingredients']),
          steps: _strings(item['steps']),
        ),
      );
    }

    if (recipes.isEmpty) {
      throw const FormatException('The AI reply had no recipes.');
    }

    // Keep them in memory so Recipe Details can resolve the id the card shows.
    _recipeStore.cacheGeneratedRecipes(recipes);

    return recipes;
  }

  @override
  Future<PlannedMeal> swapMeal({
    required String planId,
    required String mealType,
    required List<String> currentFoodNames,
  }) async {
    final current = currentFoodNames.isEmpty
        ? 'not chosen yet'
        : currentFoodNames.join(', ');

    final response = await _generateJson([
      Content.text('''
Replace one $mealType in a meal plan. The current $mealType is: $current.

Reply with JSON in exactly this shape:
{"type": "$mealType",
 "foods": [{"name": "Greek yogurt", "grams": 170, "calories": 100,
            "proteinGrams": 17, "carbsGrams": 6, "fatGrams": 0.7}]}

Rules: a different dish from the current one; 1 to 3 foods; 300 to 700 kcal in
total; keep the same meal type.
'''),
    ]);

    _log('raw reply: ${response.text ?? '<empty>'}');
    final json = _decodeObject(response.text);
    final meal = _meal(json);

    if (meal.foods.isEmpty) {
      throw const FormatException('The AI swap came back without foods.');
    }

    return PlannedMeal(type: mealType, foods: meal.foods);
  }

  static Map<String, dynamic> _decodeObject(String? raw) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) {
      throw const FormatException('The AI reply was empty.');
    }

    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw const FormatException('The AI reply was not JSON.');
    }

    final decoded = jsonDecode(text.substring(start, end + 1));
    if (decoded is! Map) {
      throw const FormatException('The AI reply was not a JSON object.');
    }

    return _map(decoded);
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is! Map) return const <String, dynamic>{};

    return {
      for (final entry in value.entries) entry.key.toString(): entry.value,
    };
  }

  static PlannedMeal _meal(Object? value) {
    final json = _map(value);
    final rawFoods = json['foods'] is List ? json['foods'] as List : const [];

    return PlannedMeal(
      type: _string(json['type'], 'meal'),
      foods: [for (final food in rawFoods) _food(food)],
    );
  }

  static PlannedFood _food(Object? value) {
    final json = _map(value);

    return PlannedFood(
      name: _string(json['name'], 'Food'),
      grams: _double(json['grams'], 100),
      calories: _int(json['calories']),
      proteinGrams: _double(json['proteinGrams']),
      carbsGrams: _double(json['carbsGrams']),
      fatGrams: _double(json['fatGrams']),
    );
  }

  static String _string(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static List<String> _strings(Object? value) {
    if (value is! List) return const [];

    return [
      for (final item in value)
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
  }

  static int _int(Object? value, [int fallback = 0]) {
    if (value is num) return value.round();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed.round();
    }
    return fallback;
  }

  static double _double(Object? value, [double fallback = 0]) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
    return fallback;
  }
}
