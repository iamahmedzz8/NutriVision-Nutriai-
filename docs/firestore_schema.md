
# NutriVision — Firestore Schema

## Project Configuration

- Project ID: nutrivision-12859
- Database: Cloud Firestore
- Plan: Spark (Free)
- Schema Version: 1
- Authentication: Email/Password and Google

## Database Structure

users/{uid}
meals/{mealId}
goals/current
weight_logs/{logId}
hydration/{date}
favorites/{favoriteId}
settings/preferences
meal_plans/{planId}

## 1. User Profile

Path: users/{uid}

Fields:
- uid: String
- name: String
- email: String
- photoUrl: String?
- age: int?
- gender: String?
- heightCm: double?
- weightKg: double?
- activityLevel: String?
- dietaryPreferences: List<String>
- personalizationCompleted: bool
- fcmToken: String? (latest Android installation token registered for the account)
- fcmTokenUpdatedAt: Timestamp? (server time of the latest token write)
- createdAt: Timestamp
- updatedAt: Timestamp

## 2. Meals

Path: users/{uid}/meals/{mealId}

Fields:
- schemaVersion: int
- name: String
- mealType: String
- timeLabel: String
- emoji: String
- items: List<Map>
- loggedAt: Timestamp
- createdAt: Timestamp
- updatedAt: Timestamp

Each item contains:
- food: Map
- servingGrams: double

Nutrition totals are calculated from meal items.

## 3. Food Data

Fields:
- id: String
- name: String
- preparation: String
- emoji: String
- category: String
- servingLabel: String
- defaultServingGrams: double
- detailServingGrams: double
- caloriesPer100g: double
- proteinPer100g: double
- carbsPer100g: double
- fatPer100g: double
- fiberPer100g: double
- sugarPer100g: double
- source: String
- externalId: String?
- imageUrl: String?
- barcode: String?

Supported sources:
- mock
- usda
- openFoodFacts
- manual

ID conventions:
- usda_{externalId}
- off_{barcode}
- manual_{uniqueId}

## 4. Nutrition Goals

Path: users/{uid}/goals/current

Fields:
- targetWeightKg: double
- dailyCalories: double
- dailyProteinGrams: double
- dailyCarbsGrams: double
- dailyFatGrams: double
- dailyWaterMl: int
- goalType: String
- updatedAt: Timestamp

## 5. Weight Logs

Path: users/{uid}/weight_logs/{logId}

Fields:
- weightKg: double
- loggedAt: Timestamp
- createdAt: Timestamp

## 6. Hydration

Path: users/{uid}/hydration/{date}

Document ID format: YYYY-MM-DD

Fields:
- date: String
- consumedMl: int
- updatedAt: Timestamp

## 7. Favorites

Path: users/{uid}/favorites/{favoriteId}

Fields:
- itemId: String
- itemType: String
- source: String
- itemData: Map
- createdAt: Timestamp

## 8. Settings

Path: users/{uid}/settings/preferences

Fields:
- language: String
- themeMode: String
- notificationsEnabled: bool
- mealRemindersEnabled: bool
- hydrationRemindersEnabled: bool
- updatedAt: Timestamp

An automated reminder sender should check these preferences before targeting
the stored FCM token. A Firebase Console test message with the token targets
the device directly and uses Android's notification permission.

## 9. AI Meal Plans

Path: users/{uid}/meal_plans/{planId}

Fields:
- name: String
- startDate: Timestamp
- endDate: Timestamp
- days: List<Map>
- createdAt: Timestamp
- updatedAt: Timestamp

Suggested meal plans must not be counted
as consumed meals until explicitly logged.

## Shared Development Rules

- Preserve Feature-First Clean Architecture.
- Use Bloc/Cubit for state management.
- Use GetIt for dependency injection.
- Never access Firestore directly from UI screens.
- Use repository contracts and data sources.
- Derive the current UID from Firebase Auth.
- Never use a hardcoded user ID.
- Store timestamps in UTC.
- Use server timestamps for creation and updates.
- Use grams for food quantities and macronutrients.
- Use kilograms for body weight.
- Use centimeters for height.
- Use milliliters for water intake.
- Round nutrition values only for display.
- Never silently treat missing API nutrients as zero.
- Never expose API keys or authentication tokens.
- Never enable paid services without approval.
- Do not duplicate shared repositories or entities.
- Do not modify another developer's feature without approval.
- Run Flutter analyze and tests before submitting a PR.

## Security Status

Seven basic Firestore rule simulations passed.

Pending:
- Field-level data validation.
- Real authentication testing.
- Firestore integration testing.
- Secure AI API integration.
- Account deletion and data cleanup.

## Implementation Status

Food and Meal models are implemented
but still require verification.

Other collection schemas are proposed
contracts pending implementation and review.
