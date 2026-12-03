
import 'package:dio/dio.dart';
import 'package:nutrivision/core/error/error_handler.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';
import 'package:nutrivision/core/network/dio_client.dart';
import 'package:nutrivision/features/food_analysis/data/models/open_food_facts_model.dart';

class OpenFoodFactsRemoteDataSource {
  final DioClient client;

  const OpenFoodFactsRemoteDataSource({
    required this.client,
  });

  static const String _productFields =
      'code,'
      'product_name,'
      'product_name_en,'
      'product_name_ar,'
      'brands,'
      'image_front_url,'
      'image_url,'
      'image_front_small_url,'
      'nutriments,'
      'quantity,'
      'product_quantity,'
      'product_quantity_unit,'
      'serving_size,'
      'serving_quantity,'
      'serving_quantity_unit,'
      'nutrition_data_per,'
      'categories_tags';

  Future<OpenFoodFactsModel?> getProductByBarcode(
      String barcode, {
        CancelToken? cancelToken,
      }) async {
    final normalizedBarcode = barcode.trim();

    // Supported retail barcode lengths:
    // EAN-8, UPC-A, EAN-13 and GTIN-14.
    if (!_isValidBarcode(normalizedBarcode)) {
      throw const FormatException(
        'Invalid product barcode.',
      );
    }

    try {
      final response =
      await client.get<Map<String, dynamic>>(
        '${ApiEndpoints.openFoodFactsProduct}'
            '/$normalizedBarcode.json',
        queryParameters: {
          'fields': _productFields,
        },
        options: Options(
          headers: {
            'User-Agent':
            'NutriVision/1.0 (Android; '
                'https://github.com/iamahmedzz8/NutriVision-Nutriai-)',
          },
        ),
        cancelToken: cancelToken,
      );

      final data = response.data;

      if (data == null) {
        throw const FormatException(
          'Empty Open Food Facts response.',
        );
      }

      final status = int.tryParse(
        '${data['status']}',
      );

      // Product does not exist in the database.
      if (status == 0) {
        return null;
      }

      if (status != 1) {
        throw const FormatException(
          'Invalid Open Food Facts response.',
        );
      }

      final rawProduct = data['product'];

      if (rawProduct is! Map) {
        throw const FormatException(
          'Missing product information.',
        );
      }

      final product = Map<String, dynamic>.from(
        rawProduct,
      );

      // Preserve the requested barcode when the
      // response does not include its own code.
      product['code'] ??=
          data['code'] ?? normalizedBarcode;

      return OpenFoodFactsModel.fromJson(
        product,
      );
    } on ErrorHandler catch (error) {
      if (error.failure.code == 404) {
        return null;
      }

      rethrow;
    }
  }

  bool _isValidBarcode(String barcode) {
    const supportedLengths = {
      8,
      12,
      13,
      14,
    };

    return supportedLengths.contains(
      barcode.length,
    ) &&
        RegExp(r'^[0-9]+$').hasMatch(barcode);
  }
}
