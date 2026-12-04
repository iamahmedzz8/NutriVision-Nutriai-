class ApiEndpoints {
  ApiEndpoints._();

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // USDA FoodData Central
  static const String usdaBaseUrl =
      'https://api.nal.usda.gov/fdc/v1/';

  static const String usdaFoodSearch = 'foods/search';
  static const String usdaFoodDetails = 'food';

  // Open Food Facts
  static const String openFoodFactsBaseUrl =
      'https://world.openfoodfacts.org/';

  static const String openFoodFactsProduct = 'api/v2/product';

  // Named API clients
  static const String usdaClient = 'usda';
  static const String openFoodFactsClient = 'openFoodFacts';
}
