
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_adapters.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/core/network/api_client_factory.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/core/network/network_info.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/services/token_storage_service.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_adapters.dart';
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
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_firestore_datasource.dart';

import 'package:nutrivision/features/recommendations/data/datasources/recipe_mock_datasource.dart';
import 'package:nutrivision/features/recommendations/data/repositories/recipe_repository_impl.dart';
import 'package:nutrivision/features/recommendations/domain/repositories/recipe_repository.dart';
import 'package:nutrivision/features/recommendations/domain/usecases/get_recipe_details_usecase.dart';
import 'package:nutrivision/features/recommendations/presentation/cubit/recipe_details_cubit.dart';

import 'package:nutrivision/features/ai/data/datasources/ai_demo_datasource.dart';
import 'package:nutrivision/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:nutrivision/features/ai/domain/repositories/ai_repository.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_cubit.dart';
import 'package:nutrivision/features/ai/data/datasources/ai_datasource.dart';
import 'package:nutrivision/features/ai/data/datasources/ai_firebase_datasource.dart';
import 'package:nutrivision/features/ai/data/datasources/meal_plan_remote_datasource.dart';
import 'package:nutrivision/features/ai/data/repositories/meal_plan_repository_impl.dart';
import 'package:nutrivision/features/ai/domain/repositories/meal_plan_repository.dart';
import 'package:nutrivision/features/personalization/data/datasources/personalization_remote_data_source.dart';
import 'package:nutrivision/features/personalization/data/repositories/personalization_repository_impl.dart';
import 'package:nutrivision/features/personalization/domain/repositories/personalization_repository.dart';
import 'package:nutrivision/features/personalization/domain/usecases/get_personalization.dart';
import 'package:nutrivision/features/personalization/domain/usecases/save_personalization.dart';
import 'package:nutrivision/features/personalization/presentation/cubit/personalization_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initServiceLocator() async {
  sl.registerLazySingleton<FirebaseAuth>(
        () => FirebaseAuth.instance,
  );

  sl.registerLazySingleton<FirebaseFirestore>(
        () => FirebaseFirestore.instance,
  );

  final sharedPreferences = await SharedPreferences.getInstance();

  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  await PrefsService.init(
    preferences: sl<SharedPreferences>(),
  );

  sl.registerLazySingleton<FlutterSecureStorage>(
        () => const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: true),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock,
      ),
    ),
  );

  sl.registerLazySingleton<TokenStorageService>(
        () => TokenStorageService(
      secureStorage: sl<FlutterSecureStorage>(),
    ),
  );

  sl.registerLazySingleton<NetworkInfo>(
        () => NetworkInfoImpl(),
  );

  sl.registerLazySingleton<Dio>(
        () => Dio(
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
    ),
  );

  sl.registerLazySingleton<DioClient>(
        () => DioClient(sl<Dio>()),
  );

  sl.registerLazySingleton<Dio>(
        () => ApiClientFactory.create(
      baseUrl: ApiEndpoints.usdaBaseUrl,
    ),
    instanceName: ApiEndpoints.usdaClient,
  );

  sl.registerLazySingleton<DioClient>(
        () => DioClient(
      sl<Dio>(instanceName: ApiEndpoints.usdaClient),
    ),
    instanceName: ApiEndpoints.usdaClient,
  );

  sl.registerLazySingleton<Dio>(
        () => ApiClientFactory.create(
      baseUrl: ApiEndpoints.openFoodFactsBaseUrl,
      headers: {
        'User-Agent': 'NutriVision/1.0 (Android)',
      },
    ),
    instanceName: ApiEndpoints.openFoodFactsClient,
  );

  sl.registerLazySingleton<DioClient>(
        () => DioClient(
      sl<Dio>(
        instanceName: ApiEndpoints.openFoodFactsClient,
      ),
    ),
    instanceName: ApiEndpoints.openFoodFactsClient,
  );

  sl.registerLazySingleton<FoodMockDataSource>(
        () => FoodMockDataSource(),
  );

  sl.registerLazySingleton<FavoritesLocalDataSource>(
        () => FavoritesLocalDataSource(
      preferences: sl<SharedPreferences>(),
    ),
  );

  sl.registerLazySingleton<MealMockDataSource>(
        () => MealMockDataSource(
      foodDataSource: sl<FoodMockDataSource>(),
    ),
  );
  sl.registerLazySingleton<MealFirestoreDataSource>(
        () => MealFirestoreDataSource(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
    ),
  );
  sl.registerLazySingleton<RecipeMockDataSource>(
        () => RecipeMockDataSource(),
  );
  sl.registerLazySingleton<AiDemoDataSource>(
        () => AiDemoDataSource(),
  );

  sl.registerLazySingleton<FoodRepository>(
        () => FoodRepositoryImpl(
      mockDataSource: sl<FoodMockDataSource>(),
    ),
  );

  sl.registerLazySingleton<FavoritesRepository>(
        () => FavoritesRepositoryImpl(
      localDataSource: sl<FavoritesLocalDataSource>(),
    ),
  );

  sl.registerLazySingleton<MealRepository>(
        () => MealRepositoryImpl(
      mockDataSource: sl<MealMockDataSource>(),
      remote: Firebase.apps.isNotEmpty ? sl<MealFirestoreDataSource>() : null,
    ),
  );
  sl.registerLazySingleton<RecipeRepository>(
        () => RecipeRepositoryImpl(
      mockDataSource: sl<RecipeMockDataSource>(),
    ),
  );
  sl.registerLazySingleton<AiDataSource>(
        () => AiFirebaseDataSource(recipes: sl<RecipeMockDataSource>()),
  );
  sl.registerLazySingleton<AiRepository>(
        () => AiRepositoryImpl(sl<AiDataSource>()),
  );
  sl.registerLazySingleton<MealPlanRemoteDataSource>(
        () => MealPlanRemoteDataSource(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
    ),
  );
  sl.registerLazySingleton<MealPlanRepository>(
        () => MealPlanRepositoryImpl(
      remote: sl<MealPlanRemoteDataSource>(),
      localMeals: sl<MealMockDataSource>(),
    ),
  );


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
  sl.registerFactory<HomeCubit>(
        () => HomeCubit(
      mealsSource: HomeMealsAdapter(sl<MealFirestoreDataSource>()),
      waterSource: HomeWaterAdapter(sl<MealFirestoreDataSource>()),
    ),
  );
  sl.registerFactory<HomeCubit>(
        () => HomeCubit(
      mealsSource: HomeMealsAdapter(
        sl<MealFirestoreDataSource>(),
      ),
      waterSource: HomeWaterAdapter(
        sl<MealFirestoreDataSource>(),
      ),
    ),
  );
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
  sl.registerFactory<NutriAiCubit>(
        () => NutriAiCubit(
      sl<AiRepository>(),
      sl<UpdateMealUseCase>(),
      sl<MealPlanRepository>(),
    ),
  );

  sl.registerFactoryParam<FavoritesCubit, FavoriteType, void>(
        (initialTab, _) => FavoritesCubit(
      getFavoritesUseCase: sl<GetFavoritesUseCase>(),
      favoritesRepository: sl<FavoritesRepository>(),
      initialTab: initialTab,
    ),
  );
  sl.registerLazySingleton<PersonalizationRemoteDataSource>(
        () => PersonalizationRemoteDataSource(
      sl<FirebaseFirestore>(),
    ),
  );

  sl.registerLazySingleton<PersonalizationRepository>(
        () => PersonalizationRepositoryImpl(
      sl<PersonalizationRemoteDataSource>(),
      sl<FirebaseAuth>(),
    ),
  );

  sl.registerLazySingleton<GetPersonalization>(
        () => GetPersonalization(
      sl<PersonalizationRepository>(),
    ),
  );

  sl.registerLazySingleton<SavePersonalization>(
        () => SavePersonalization(
      sl<PersonalizationRepository>(),
    ),
  );

  sl.registerFactory<PersonalizationCubit>(
        () => PersonalizationCubit(
      sl<GetPersonalization>(),
      sl<SavePersonalization>(),
    ),
  );
}
