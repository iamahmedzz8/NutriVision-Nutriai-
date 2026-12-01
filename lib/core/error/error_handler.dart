import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nutrivision/core/error/failure.dart';

class ErrorHandler implements Exception {
  final Failure failure;

  ErrorHandler.handle(Object error)
      : failure = _handleError(error);

  static Failure _handleError(Object error) {
    if (error is ErrorHandler) {
      return error.failure;
    }

    if (error is FirebaseException) {
      return _handleFirebaseError(error);
    }

    if (error is! DioException) {
      return DataSource.customDefault.getFailure();
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return DataSource.connectTimeout.getFailure();

      case DioExceptionType.sendTimeout:
        return DataSource.sendTimeout.getFailure();

      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return DataSource.receiveTimeout.getFailure();

      case DioExceptionType.connectionError:
        return DataSource.noInternetConnection.getFailure();

      case DioExceptionType.cancel:
        return DataSource.cancel.getFailure();

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return DataSource.customDefault.getFailure();

      case DioExceptionType.badResponse:
        return _handleResponseError(error.response);
    }
  }

  static Failure _handleResponseError(
      Response<dynamic>? response,
      ) {
    final statusCode = response?.statusCode;
    final defaultFailure = _failureForStatusCode(statusCode);

    return Failure(
      code: statusCode ?? defaultFailure.code,
      message: defaultFailure.message,
    );
  }

  static Failure _failureForStatusCode(int? statusCode) {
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

      case 408:
        return DataSource.receiveTimeout.getFailure();

      case 429:
        return DataSource.tooManyRequests.getFailure();

      case 503:
        return DataSource.serviceUnavailable.getFailure();

      default:
        if (statusCode != null && statusCode >= 500) {
          return DataSource.internalServerError.getFailure();
        }

        return DataSource.customDefault.getFailure();
    }
  }

  static Failure _handleFirebaseError(
      FirebaseException error,
      ) {
    switch (error.code) {
      case 'invalid-email':
        return Failure(
          code: 400,
          message: 'Please enter a valid email address.',
        );

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return Failure(
          code: 401,
          message: 'Invalid email or password.',
        );

      case 'email-already-in-use':
        return Failure(
          code: 409,
          message: 'Unable to create an account with this email.',
        );

      case 'weak-password':
        return Failure(
          code: 400,
          message: 'Please choose a stronger password.',
        );

      case 'user-disabled':
        return Failure(
          code: 403,
          message: 'This account has been disabled.',
        );

      case 'operation-not-allowed':
        return Failure(
          code: 403,
          message: 'This authentication method is unavailable.',
        );

      case 'account-exists-with-different-credential':
        return Failure(
          code: 409,
          message: 'Please sign in using your original sign-in method.',
        );

      case 'requires-recent-login':
        return Failure(
          code: 401,
          message: 'Please sign in again to continue.',
        );

      case 'permission-denied':
        return DataSource.forbidden.getFailure();

      case 'unauthenticated':
        return DataSource.unAuthorised.getFailure();

      case 'not-found':
        return DataSource.notFound.getFailure();

      case 'network-request-failed':
        return DataSource.noInternetConnection.getFailure();

      case 'too-many-requests':
      case 'resource-exhausted':
        return DataSource.tooManyRequests.getFailure();

      case 'unavailable':
        return DataSource.serviceUnavailable.getFailure();

      case 'deadline-exceeded':
        return DataSource.receiveTimeout.getFailure();

      case 'cancelled':
        return DataSource.cancel.getFailure();

      default:
        return DataSource.customDefault.getFailure();
    }
  }

  @override
  String toString() => failure.message;
}

enum DataSource {
  badRequest,
  forbidden,
  unAuthorised,
  notFound,
  internalServerError,
  tooManyRequests,
  serviceUnavailable,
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

      case DataSource.tooManyRequests:
        return Failure(
          code: ResponseCode.tooManyRequests,
          message: ResponseMessage.tooManyRequests,
        );

      case DataSource.serviceUnavailable:
        return Failure(
          code: ResponseCode.serviceUnavailable,
          message: ResponseMessage.serviceUnavailable,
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
  static const int tooManyRequests = 429;
  static const int internalServerError = 500;
  static const int serviceUnavailable = 503;

  static const int connectTimeout = -1;
  static const int cancel = -2;
  static const int receiveTimeout = -3;
  static const int sendTimeout = -4;
  static const int noInternetConnection = -6;
  static const int customDefault = -7;
}

class ResponseMessage {
  static const String badRequest =
      'Invalid request. Please try again.';

  static const String unAuthorised =
      'Authentication required. Please sign in.';

  static const String forbidden =
      'You do not have permission to perform this action.';

  static const String notFound =
      'The requested resource was not found.';

  static const String tooManyRequests =
      'Usage limit reached. Please try again later.';

  static const String internalServerError =
      'Server error. Please try again later.';

  static const String serviceUnavailable =
      'Service temporarily unavailable. Please try again later.';

  static const String connectTimeout =
      'Connection timeout. Please try again.';

  static const String cancel =
      'Request canceled.';

  static const String receiveTimeout =
      'Response timeout. Please try again.';

  static const String sendTimeout =
      'Request timeout. Please try again.';

  static const String noInternetConnection =
      'Unable to connect. Please check your internet connection.';

  static const String customDefault =
      'Something went wrong. Please try again.';
}
