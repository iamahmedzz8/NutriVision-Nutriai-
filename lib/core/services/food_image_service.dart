class FoodImageService {
  const FoodImageService._();

  static const String _basePath = 'assets/images/foods';

  static bool matches(String name, String pattern) {
    return RegExp(
      '\\b(?:$pattern)\\b',
      caseSensitive: false,
    ).hasMatch(name);
  }

  static String? assetFor(String name) {
    final text = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Avoid misleading images for oils and supplements.
    if (matches(text, 'oil|oils|supplement|supplements')) {
      return null;
    }

    if (matches(text, 'fish sticks?|fish fingers?')) {
      return '$_basePath/fish_sticks.webp';
    }

    if (matches(text, 'french fries|potato fries')) {
      return '$_basePath/french_fries.webp';
    }

    if (matches(text, 'chicken') &&
        matches(text, 'fried') &&
        !matches(text, 'rice|sandwich|salad')) {
      return '$_basePath/fried_chicken.webp';
    }

    if (matches(text, 'chicken breast') &&
        !matches(text, 'raw|fried|sandwich|salad')) {
      return '$_basePath/chicken_breast.webp';
    }

    if (matches(text, 'salmon') &&
        !matches(
          text,
          'raw|sandwich|cake|patty|salad|smoked',
        )) {
      return '$_basePath/salmon.webp';
    }

    if (matches(text, 'white rice') &&
        !matches(text, 'raw|dry|uncooked|fried')) {
      return '$_basePath/white_rice.webp';
    }

    if (matches(text, 'boiled') &&
        matches(text, 'eggs?')) {
      return '$_basePath/boiled_egg.webp';
    }

    if (matches(text, 'bananas?') &&
        !matches(
          text,
          'cake|bread|milk|chips|dried|pie|pudding|smoothie',
        )) {
      return '$_basePath/banana.webp';
    }

    if (matches(text, 'apples?') &&
        !matches(
          text,
          'juice|pie|cake|sauce|dried|candy|butter',
        )) {
      return '$_basePath/apple.webp';
    }

    if (matches(text, 'oatmeal') &&
        !matches(text, 'cookie|cookies|bread|raw|dry')) {
      return '$_basePath/oatmeal.webp';
    }

    if (matches(text, 'broccoli') &&
        !matches(text, 'soup|salad|sauce|raw')) {
      return '$_basePath/broccoli.webp';
    }

    if (matches(text, 'tuna') &&
        matches(text, 'water|canned') &&
        !matches(text, 'salad|sandwich|oil')) {
      return '$_basePath/tuna.webp';
    }

    if (matches(text, 'salad') &&
        !matches(
          text,
          'chicken|tuna|potato|egg|pasta|fish|fruit',
        )) {
      return '$_basePath/salad.webp';
    }

    return null;
  }

  static String categoryFor(String name) {
    final text = name.toLowerCase();

    if (matches(text, 'oil|oils')) return 'Other';

    if (matches(text, 'french fries|potato|potatoes')) {
      return 'Potatoes';
    }

    if (matches(text, 'chicken')) return 'Chicken';
    if (matches(text, 'tuna')) return 'Tuna';

    if (matches(
      text,
      'fish|salmon|cod|tilapia|sardines?|mackerel|'
          'trout|herring|anchovies|eel',
    )) {
      return 'Fish';
    }

    if (matches(text, 'rice')) return 'Rice';
    if (matches(text, 'eggs?')) return 'Eggs';
    if (matches(text, 'oats?|oatmeal')) return 'Oats';

    if (matches(
      text,
      'apples?|bananas?|oranges?|mango|mangoes|'
          'grapes?|strawberry|strawberries|'
          'watermelon|peaches|peach|pineapple|pears?',
    )) {
      return 'Fruits';
    }

    if (matches(
      text,
      'broccoli|carrots?|spinach|lettuce|'
          'cucumbers?|tomatoes|tomato|cabbage|'
          'cauliflower|salad',
    )) {
      return 'Vegetables';
    }

    if (matches(text, 'beef|steak|lamb|meat')) {
      return 'Meat';
    }

    if (matches(text, 'milk|cheese|yogurt')) {
      return 'Dairy';
    }

    if (matches(text, 'bread|toast|bun|buns')) {
      return 'Bread';
    }

    if (matches(text, 'pasta|spaghetti|macaroni')) {
      return 'Pasta';
    }

    return 'Other';
  }

  static String emojiFor(
      String name, {
        String fallback = '🍽️',
      }) {
    if (matches(name, 'oil|oils')) return '🫗';
    if (matches(name, 'french fries')) return '🍟';
    if (matches(name, 'bananas?')) return '🍌';
    if (matches(name, 'pineapple')) return '🍍';
    if (matches(name, 'apples?')) return '🍎';
    if (matches(name, 'oranges?')) return '🍊';
    if (matches(name, 'grapes?')) return '🍇';
    if (matches(name, 'strawberry|strawberries')) return '🍓';
    if (matches(name, 'watermelon')) return '🍉';
    if (matches(name, 'carrots?')) return '🥕';
    if (matches(name, 'tomatoes|tomato')) return '🍅';

    return switch (categoryFor(name)) {
      'Chicken' => '🍗',
      'Rice' => '🍚',
      'Eggs' => '🍳',
      'Tuna' => '🐟',
      'Fish' => '🐟',
      'Potatoes' => '🥔',
      'Oats' => '🥣',
      'Fruits' => '🍎',
      'Vegetables' => '🥦',
      'Meat' => '🥩',
      'Dairy' => '🥛',
      'Bread' => '🍞',
      'Pasta' => '🍝',
      _ => fallback.trim().isEmpty ? '🍽️' : fallback,
    };
  }
}
