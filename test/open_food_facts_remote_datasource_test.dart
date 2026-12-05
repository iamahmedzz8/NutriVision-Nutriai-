
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/error/error_handler.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/features/food_analysis/data/datasources/open_food_facts_remote_datasource.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

void main() {
  late Dio dio;
  late OpenFoodFactsRemoteDataSource dataSource;

  const barcode = '3017620422003';

  final productJson = <String, dynamic>{
    'code': barcode,
    'product_name': 'Nutella',
    'brands': 'Ferrero',
    'image_front_url':
    'https://images.example.com/nutella.jpg',
    'product_quantity_unit': 'g',
    'nutriments': {
      'energy-kcal_100g': 539,
      'proteins_100g': 6.3,
      'carbohydrates_100g': 57.5,
      'fat_100g': 30.9,
    },
  };

  setUp(() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.openFoodFactsBaseUrl,
      ),
    );

    dataSource = OpenFoodFactsRemoteDataSource(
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

          if (statusCode >= 200 &&
              statusCode < 300) {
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

  group('OpenFoodFactsRemoteDataSource', () {
    test('returns product from successful barcode lookup',
            () async {
          mockResponse(
            {
              'status': 1,
              'code': barcode,
              'product': productJson,
            },
            onRequest: (options) {
              expect(options.method, 'GET');

              expect(
                options.path,
                '${ApiEndpoints.openFoodFactsProduct}'
                    '/$barcode.json',
              );

              expect(
                options.queryParameters['fields'],
                contains('nutriments'),
              );
            },
          );

          final food =
          await dataSource.getProductByBarcode(barcode);

          expect(food, isNotNull);
          expect(food!.id, 'off_$barcode');
          expect(food.name, 'Nutella');
          expect(food.source, FoodSource.openFoodFacts);
          expect(food.caloriesPer100g, 539);
        });

    test('trims barcode before sending request', () async {
      mockResponse(
        {
          'status': 1,
          'product': productJson,
        },
        onRequest: (options) {
          expect(
            options.path,
            endsWith('/$barcode.json'),
          );
        },
      );

      final food = await dataSource.getProductByBarcode(
        '  $barcode  ',
      );

      expect(food, isNotNull);
    });

    test('rejects invalid barcode without sending request',
            () async {
          var requestCount = 0;

          mockResponse(
            {},
            onRequest: (_) => requestCount++,
          );

          await expectLater(
            dataSource.getProductByBarcode('invalid'),
            throwsFormatException,
          );

          expect(requestCount, 0);
        });

    test('returns null when product is not found', () async {
      mockResponse({
        'status': 0,
        'status_verbose': 'product not found',
      });

      final food =
      await dataSource.getProductByBarcode(barcode);

      expect(food, isNull);
    });

    test('returns null for HTTP 404', () async {
      mockResponse(
        {'status': 0},
        statusCode: 404,
      );

      final food =
      await dataSource.getProductByBarcode(barcode);

      expect(food, isNull);
    });

    test('uses requested barcode when response code is missing',
            () async {
          final product =
          Map<String, dynamic>.from(productJson)
            ..remove('code');

          mockResponse({
            'status': 1,
            'product': product,
          });

          final food =
          await dataSource.getProductByBarcode(barcode);

          expect(food!.barcode, barcode);
          expect(food.id, 'off_$barcode');
        });

    test('rejects malformed response', () async {
      mockResponse({
        'unexpected': true,
      });

      await expectLater(
        dataSource.getProductByBarcode(barcode),
        throwsFormatException,
      );
    });

    test('rejects product with incomplete nutrition', () async {
      mockResponse({
        'status': 1,
        'product': {
          'code': barcode,
          'product_name': 'Incomplete Product',
          'nutriments': {},
        },
      });

      await expectLater(
        dataSource.getProductByBarcode(barcode),
        throwsFormatException,
      );
    });

    test('handles HTTP 429 rate limit', () async {
      mockResponse(
        {'message': 'Rate limit exceeded'},
        statusCode: 429,
      );

      await expectLater(
        dataSource.getProductByBarcode(barcode),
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
        dataSource.getProductByBarcode(barcode),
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
