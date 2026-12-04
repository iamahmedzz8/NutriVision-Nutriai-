import '../../domain/failures/auth_failure.dart';

enum AuthStatus { initial, loading, success, failure }

class AuthState {
  final AuthStatus status;
  final AuthFailureType? failure;

  const AuthState._(this.status, [this.failure]);

  const AuthState.initial() : this._(AuthStatus.initial);

  const AuthState.loading() : this._(AuthStatus.loading);

  const AuthState.success() : this._(AuthStatus.success);

  const AuthState.failure(AuthFailureType failure)
      : this._(AuthStatus.failure, failure);
}