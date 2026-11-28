import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/api_interceptors.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/core/network/network_info.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/services/token_storage_service.dart';
import 'package:nutrivision/features/favorites/data/datasources/favorites_local_datasource.dart';
import 'package:nutrivision/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:nutrivision/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:nutrivision/features/favorites/domain/usecases/toggle_favorite_usecase.dart';
import 'package:nutrivision/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/food_mock_datasource.dart';
import 'package:nutrivision/features/food_analysis/data/repositories/food_repository_impl.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/get_food_details_usecase.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/search_foods_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/food_details_cubit.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/search_food_cubit.dart';
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/data/repositories/meal_repository_impl.dart';
import 'package:nutrivision/features/meal_tracking/domain/repositories/meal_repository.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/get_meal_details_usecase.dart';
import 'package:nutrivision/features/meal_tracking/domain/usecases/update_meal_usecase.dart';
import 'package:nutrivision/features/meal_tracking/presentation/cubit/meal_details_cubit.dart';
import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/data/repositories/recipe_repository_impl.dart';
import 'package:nutrivision/features/recommendations/domain/repositories/recipe_repository.dart';
import 'package:nutrivision/features/recommendations/domain/usecases/get_recipe_details_usecase.dart';
import 'package:nutrivision/features/recommendations/presentation/cubit/recipe_details_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initServiceLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  await PrefsService.init(preferences: sl<SharedPreferences>());

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  sl.registerLazySingleton<TokenStorageService>(
    () => TokenStorageService(secureStorage: sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: ApiEndpoints.connectTimeout,
        receiveTimeout: ApiEndpoints.receiveTimeout,
        sendTimeout: ApiEndpoints.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(tokenStorage: sl<TokenStorageService>()),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      );
    }

    return dio;
  });

  sl.registerLazySingleton<DioClient>(() => DioClient(sl<Dio>()));

  // Data Sources
  sl.registerLazySingleton<FoodMockDataSource>(() => FoodMockDataSource());
  sl.registerLazySingleton<FavoritesLocalDataSource>(
    () => FavoritesLocalDataSource(preferences: sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<MealMockDataSource>(
    () => MealMockDataSource(foodDataSource: sl<FoodMockDataSource>()),
  );
  sl.registerLazySingleton<RecipeMockDataSource>(() => RecipeMockDataSource());

  // Repositories
  sl.registerLazySingleton<FoodRepository>(
    () => FoodRepositoryImpl(mockDataSource: sl<FoodMockDataSource>()),
  );
  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(
      localDataSource: sl<FavoritesLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<MealRepository>(
    () => MealRepositoryImpl(mockDataSource: sl<MealMockDataSource>()),
  );
  sl.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(mockDataSource: sl<RecipeMockDataSource>()),
  );

  // Use Cases
  sl.registerLazySingleton<SearchFoodsUseCase>(
    () => SearchFoodsUseCase(sl<FoodRepository>()),
  );
  sl.registerLazySingleton<GetFoodDetailsUseCase>(
    () => GetFoodDetailsUseCase(sl<FoodRepository>()),
  );
  sl.registerLazySingleton<GetFavoritesUseCase>(
    () => GetFavoritesUseCase(sl<FavoritesRepository>()),
  );
  sl.registerLazySingleton<ToggleFavoriteUseCase>(
    () => ToggleFavoriteUseCase(sl<FavoritesRepository>()),
  );
  sl.registerLazySingleton<GetMealDetailsUseCase>(
    () => GetMealDetailsUseCase(sl<MealRepository>()),
  );
  sl.registerLazySingleton<UpdateMealUseCase>(
    () => UpdateMealUseCase(sl<MealRepository>()),
  );
  sl.registerLazySingleton<GetRecipeDetailsUseCase>(
    () => GetRecipeDetailsUseCase(sl<RecipeRepository>()),
  );

  // Cubits
  sl.registerFactory<SearchFoodCubit>(
    () => SearchFoodCubit(
      searchFoodsUseCase: sl<SearchFoodsUseCase>(),
      foodRepository: sl<FoodRepository>(),
    ),
  );
  sl.registerFactory<FoodDetailsCubit>(
    () => FoodDetailsCubit(
      getFoodDetailsUseCase: sl<GetFoodDetailsUseCase>(),
      favoritesRepository: sl<FavoritesRepository>(),
      toggleFavoriteUseCase: sl<ToggleFavoriteUseCase>(),
      updateMealUseCase: sl<UpdateMealUseCase>(),
    ),
  );
  sl.registerFactory<MealDetailsCubit>(
    () => MealDetailsCubit(
      getMealDetailsUseCase: sl<GetMealDetailsUseCase>(),
      updateMealUseCase: sl<UpdateMealUseCase>(),
    ),
  );
  sl.registerFactory<RecipeDetailsCubit>(
    () => RecipeDetailsCubit(
      getRecipeDetailsUseCase: sl<GetRecipeDetailsUseCase>(),
      favoritesRepository: sl<FavoritesRepository>(),
      toggleFavoriteUseCase: sl<ToggleFavoriteUseCase>(),
      updateMealUseCase: sl<UpdateMealUseCase>(),
    ),
  );
  sl.registerFactoryParam<FavoritesCubit, FavoriteType, void>(
    (initialTab, _) => FavoritesCubit(
      getFavoritesUseCase: sl<GetFavoritesUseCase>(),
      favoritesRepository: sl<FavoritesRepository>(),
      initialTab: initialTab,
    ),
  );
}
