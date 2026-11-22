import 'package:dio/dio.dart';
import 'package:nutrivision/core/services/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorageService tokenStorage;

  AuthInterceptor({required this.tokenStorage});

  static const String skipAuthKey = 'skipAuth';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    try {
      final token = await tokenStorage.getAccessToken();

      if (token != null &&
          token.isNotEmpty &&
          !options.headers.containsKey('Authorization')) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }
}
