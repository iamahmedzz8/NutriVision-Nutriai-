import 'package:dio/dio.dart';
import 'package:nutrivision/core/network/api_endpoints.dart';

class ApiClientFactory {
  ApiClientFactory._();

  static Dio create({
    required String baseUrl,
    Map<String, dynamic>? headers,
  }) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiEndpoints.connectTimeout,
        receiveTimeout: ApiEndpoints.receiveTimeout,
        sendTimeout: ApiEndpoints.sendTimeout,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          ...?headers,
        },
      ),
    );
  }
}
