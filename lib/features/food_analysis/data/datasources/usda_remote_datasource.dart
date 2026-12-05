import 'package:dio/dio.dart';
import 'package:nutrivision/core/config/api_config.dart';
import 'package:nutrivision/core/error/error_handler.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/features/food_analysis/data/models/usda_food_model.dart';

class UsdaRemoteDataSource {
  final DioClient client;

  const UsdaRemoteDataSource({
    required this.client,
  });

  Future<List<UsdaFoodModel>> searchFoods({
    required String query,
    int pageNumber = 1,
    int pageSize = 25,
    CancelToken? cancelToken,
  }) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return [];
    }

    final response = await client.get<Map<String, dynamic>>(
      ApiEndpoints.usdaFoodSearch,
      queryParameters: {
        'api_key': ApiConfig.usdaApiKey,
        'query': trimmedQuery,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
      cancelToken: cancelToken,
    );

    final data = response.data;

    if (data == null || data['foods'] is! List) {
      throw const FormatException(
        'Invalid USDA search response.',
      );
    }

    final foods = data['foods'] as List;
    final results = <UsdaFoodModel>[];
    final seenIds = <String>{};

    for (final food in foods) {
      if (food is! Map<String, dynamic>) {
        continue;
      }

      try {
        final model = UsdaFoodModel.fromJson(food);

        if (seenIds.add(model.id)) {
          results.add(model);
        }
      } on FormatException {
        continue;
      }
    }

    return results;
  }

  Future<UsdaFoodModel?> getFoodById(
      String id, {
        CancelToken? cancelToken,
      }) async {
    final externalId = id.startsWith('usda_')
        ? id.substring(5)
        : id;

    final fdcId = int.tryParse(externalId);

    if (fdcId == null || fdcId <= 0) {
      return null;
    }

    try {
      final response =
      await client.get<Map<String, dynamic>>(
        '${ApiEndpoints.usdaFoodDetails}/$fdcId',
        queryParameters: {
          'api_key': ApiConfig.usdaApiKey,
          'format': 'full',
        },
        cancelToken: cancelToken,
      );

      final data = response.data;

      if (data == null) {
        throw const FormatException(
          'Invalid USDA food details response.',
        );
      }

      return UsdaFoodModel.fromJson(data);
    } on ErrorHandler catch (error) {
      if (error.failure.code == 404) {
        return null;
      }

      rethrow;
    }
  }
}
