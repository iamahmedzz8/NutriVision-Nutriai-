import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/core/error/error_handler.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/usda_remote_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

void main() {
  late Dio dio;
  late UsdaRemoteDataSource dataSource;

  final foodJson = <String, dynamic>{
    'fdcId': 123456,
    'description': 'Chicken breast, grilled',
    'foodNutrients': [
      {
        'nutrientId': 1008,
        'unitName': 'KCAL',
        'value': 165,
      },
      {
        'nutrientId': 1003,
        'unitName': 'G',
        'value': 31,
      },
      {
        'nutrientId': 1005,
        'unitName': 'G',
        'value': 0,
      },
      {
        'nutrientId': 1004,
        'unitName': 'G',
        'value': 3.5,
      },
    ],
  };

  setUp(() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.usdaBaseUrl,
      ),
    );

    dataSource = UsdaRemoteDataSource(
      client: DioClient(dio),
    );
  });

  tearDown(() {
    dio.close(force: true);
  });

  void mockResponse(
      Object? data, {
        int statusCode = 200,
        void Function(RequestOptions)? onRequest,
      }) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          onRequest?.call(options);

          final response = Response<dynamic>(
            requestOptions: options,
            data: data,
            statusCode: statusCode,
          );

          if (statusCode >= 200 && statusCode < 300) {
            handler.resolve(response);
          } else {
            handler.reject(
              DioException(
                requestOptions: options,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          }
        },
      ),
    );
  }

  group('UsdaRemoteDataSource', () {
    test('returns foods from successful search', () async {
      mockResponse(
        {
          'foods': [foodJson],
        },
        onRequest: (options) {
          expect(options.method, 'GET');
          expect(options.path, ApiEndpoints.usdaFoodSearch);
          expect(options.queryParameters['query'], 'chicken');
          expect(options.queryParameters['pageNumber'], 1);
          expect(options.queryParameters['pageSize'], 25);
          expect(
            options.queryParameters['api_key'],
            isNotEmpty,
          );
        },
      );

      final results = await dataSource.searchFoods(
        query: 'chicken',
      );

      expect(results.length, 1);
      expect(results.first.id, 'usda_123456');
      expect(results.first.source, FoodSource.usda);
      expect(results.first.caloriesPer100g, 165);
    });

    test('does not send request for empty query', () async {
      var requestCount = 0;

      mockResponse(
        {'foods': []},
        onRequest: (_) => requestCount++,
      );

      final results = await dataSource.searchFoods(
        query: '   ',
      );

      expect(results, isEmpty);
      expect(requestCount, 0);
    });

    test('returns empty list when no foods exist', () async {
      mockResponse({'foods': []});

      final results = await dataSource.searchFoods(
        query: 'unknown food',
      );

      expect(results, isEmpty);
    });

    test('removes duplicate foods', () async {
      mockResponse({
        'foods': [foodJson, foodJson],
      });

      final results = await dataSource.searchFoods(
        query: 'chicken',
      );

      expect(results.length, 1);
    });

    test('skips incomplete food records', () async {
      mockResponse({
        'foods': [
          foodJson,
          {
            'fdcId': 999,
            'description': 'Invalid food',
            'foodNutrients': [],
          },
        ],
      });

      final results = await dataSource.searchFoods(
        query: 'chicken',
      );

      expect(results.length, 1);
      expect(results.first.id, 'usda_123456');
    });

    test('rejects malformed search response', () async {
      mockResponse({'unexpected': []});

      await expectLater(
        dataSource.searchFoods(query: 'chicken'),
        throwsFormatException,
      );
    });

    test('gets food details using prefixed ID', () async {
      mockResponse(
        foodJson,
        onRequest: (options) {
          expect(
            options.path,
            '${ApiEndpoints.usdaFoodDetails}/123456',
          );
          expect(options.queryParameters['format'], 'full');
        },
      );

      final food = await dataSource.getFoodById(
        'usda_123456',
      );

      expect(food, isNotNull);
      expect(food!.id, 'usda_123456');
      expect(food.proteinPer100g, 31);
    });

    test('returns null for invalid food ID', () async {
      var requestCount = 0;

      mockResponse(
        foodJson,
        onRequest: (_) => requestCount++,
      );

      final food = await dataSource.getFoodById(
        'invalid_id',
      );

      expect(food, isNull);
      expect(requestCount, 0);
    });

    test('returns null for HTTP 404', () async {
      mockResponse(
        {'message': 'Food not found'},
        statusCode: 404,
      );

      final food = await dataSource.getFoodById(
        'usda_123456',
      );

      expect(food, isNull);
    });

    test('handles HTTP 429 rate limit', () async {
      mockResponse(
        {'message': 'Rate limit exceeded'},
        statusCode: 429,
      );

      await expectLater(
        dataSource.searchFoods(query: 'chicken'),
        throwsA(
          isA<ErrorHandler>().having(
                (error) => error.failure.code,
            'failure code',
            429,
          ),
        ),
      );
    });

    test('handles HTTP 500 server error', () async {
      mockResponse(
        {'message': 'Server error'},
        statusCode: 500,
      );

      await expectLater(
        dataSource.searchFoods(query: 'chicken'),
        throwsA(
          isA<ErrorHandler>().having(
                (error) => error.failure.code,
            'failure code',
            500,
          ),
        ),
      );
    });
  });
}
