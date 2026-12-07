
import '../../domain/failures/auth_failure.dart';

enum AuthStatus {
  initial,
  loading,
  success,
  failure,
}

enum AuthOperation {
  email,
  google,
}

class AuthState {
  final AuthStatus status;
  final AuthFailureType? failure;
  final AuthOperation? operation;

  const AuthState._(
      this.status, [
        this.failure,
        this.operation,
      ]);

  const AuthState.initial()
      : this._(AuthStatus.initial);

  const AuthState.loading({
    AuthOperation operation = AuthOperation.email,
  }) : this._(
    AuthStatus.loading,
    null,
    operation,
  );

  const AuthState.success()
      : this._(AuthStatus.success);

  const AuthState.failure(AuthFailureType failure)
      : this._(AuthStatus.failure, failure);

  bool get isLoading =>
      status == AuthStatus.loading;

  bool get isEmailLoading =>
      isLoading && operation == AuthOperation.email;

  bool get isGoogleLoading =>
      isLoading && operation == AuthOperation.google;
}
