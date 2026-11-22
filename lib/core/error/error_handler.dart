import 'package:dio/dio.dart';
import 'package:nutrivision/core/error/failure.dart';

class ErrorHandler implements Exception {
  final Failure failure;

  ErrorHandler.handle(Object error) : failure = _handleError(error);

  static Failure _handleError(Object error) {
    if (error is! DioException) {
      return DataSource.customDefault.getFailure();
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return DataSource.connectTimeout.getFailure();

      case DioExceptionType.sendTimeout:
        return DataSource.sendTimeout.getFailure();

      case DioExceptionType.receiveTimeout:
        return DataSource.receiveTimeout.getFailure();

      case DioExceptionType.connectionError:
        return DataSource.noInternetConnection.getFailure();

      case DioExceptionType.cancel:
        return DataSource.cancel.getFailure();

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case DioExceptionType.transformTimeout:
        return DataSource.customDefault.getFailure();

      case DioExceptionType.badResponse:
        return _handleResponseError(error.response);
    }
  }

  static Failure _handleResponseError(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final serverMessage = _extractMessage(response?.data);

    final defaultFailure = _failureForStatusCode(statusCode);

    return Failure(
      code: statusCode ?? ResponseCode.customDefault,
      message: serverMessage ?? defaultFailure.message,
    );
  }

  static Failure _failureForStatusCode(int? statusCode) {
    if (statusCode == null) {
      return DataSource.customDefault.getFailure();
    }

    if (statusCode >= 500) {
      return DataSource.internalServerError.getFailure();
    }

    switch (statusCode) {
      case 400:
      case 422:
        return DataSource.badRequest.getFailure();

      case 401:
        return DataSource.unAuthorised.getFailure();

      case 403:
        return DataSource.forbidden.getFailure();

      case 404:
        return DataSource.notFound.getFailure();

      default:
        return DataSource.customDefault.getFailure();
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map) {
      for (final key in ['message', 'title', 'detail']) {
        final value = data[key];

        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
    }

    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return null;
  }
}

enum DataSource {
  badRequest,
  forbidden,
  unAuthorised,
  notFound,
  internalServerError,
  connectTimeout,
  cancel,
  receiveTimeout,
  sendTimeout,
  noInternetConnection,
  customDefault,
}

extension DataSourceExtension on DataSource {
  Failure getFailure() {
    switch (this) {
      case DataSource.badRequest:
        return Failure(
          code: ResponseCode.badRequest,
          message: ResponseMessage.badRequest,
        );

      case DataSource.forbidden:
        return Failure(
          code: ResponseCode.forbidden,
          message: ResponseMessage.forbidden,
        );

      case DataSource.unAuthorised:
        return Failure(
          code: ResponseCode.unAuthorised,
          message: ResponseMessage.unAuthorised,
        );

      case DataSource.notFound:
        return Failure(
          code: ResponseCode.notFound,
          message: ResponseMessage.notFound,
        );

      case DataSource.internalServerError:
        return Failure(
          code: ResponseCode.internalServerError,
          message: ResponseMessage.internalServerError,
        );

      case DataSource.connectTimeout:
        return Failure(
          code: ResponseCode.connectTimeout,
          message: ResponseMessage.connectTimeout,
        );

      case DataSource.cancel:
        return Failure(
          code: ResponseCode.cancel,
          message: ResponseMessage.cancel,
        );

      case DataSource.receiveTimeout:
        return Failure(
          code: ResponseCode.receiveTimeout,
          message: ResponseMessage.receiveTimeout,
        );

      case DataSource.sendTimeout:
        return Failure(
          code: ResponseCode.sendTimeout,
          message: ResponseMessage.sendTimeout,
        );

      case DataSource.noInternetConnection:
        return Failure(
          code: ResponseCode.noInternetConnection,
          message: ResponseMessage.noInternetConnection,
        );

      case DataSource.customDefault:
        return Failure(
          code: ResponseCode.customDefault,
          message: ResponseMessage.customDefault,
        );
    }
  }
}

class ResponseCode {
  static const int badRequest = 400;
  static const int unAuthorised = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int internalServerError = 500;

  static const int connectTimeout = -1;
  static const int cancel = -2;
  static const int receiveTimeout = -3;
  static const int sendTimeout = -4;
  static const int noInternetConnection = -6;
  static const int customDefault = -7;
}

class ResponseMessage {
  static const String badRequest = 'Bad Request';
  static const String unAuthorised = 'Unauthorized';
  static const String forbidden = 'Forbidden';
  static const String notFound = 'Not Found';
  static const String internalServerError = 'Server Error';

  static const String connectTimeout = 'Connection Timeout';
  static const String cancel = 'Request Canceled';
  static const String receiveTimeout = 'Receive Timeout';
  static const String sendTimeout = 'Send Timeout';
  static const String noInternetConnection = 'No Internet Connection';
  static const String customDefault = 'Something went wrong';
}
