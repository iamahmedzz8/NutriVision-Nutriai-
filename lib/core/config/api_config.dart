class ApiConfig {
  ApiConfig._();

  static const String usdaApiKey = String.fromEnvironment(
    'USDA_API_KEY',
    defaultValue: 'DEMO_KEY',
  );
}