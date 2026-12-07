
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository)
      : super(const AuthState.initial());

  final AuthRepository _repository;

  Future<void> signIn({
    required String email,
    required String password,
  }) {
    return _run(
          () => _repository.signIn(
        email: email,
        password: password,
      ),
    );
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(
          () => _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      ),
    );
  }

  Future<void> signInWithGoogle(
      Future<bool> Function() action,
      ) async {
    if (isClosed || state.isLoading) return;

    emit(
      const AuthState.loading(
        operation: AuthOperation.google,
      ),
    );

    try {
      final success = await action();

      if (isClosed) return;

      if (success) {
        emit(const AuthState.success());
      } else {
        // The user cancelled Google Sign-In.
        emit(const AuthState.initial());
      }
    } on AuthFailure catch (failure) {
      if (isClosed) return;

      emit(AuthState.failure(failure.type));
    } catch (_) {
      if (isClosed) return;

      emit(
        const AuthState.failure(
          AuthFailureType.unknown,
        ),
      );
    }
  }

  Future<void> _run(
      Future<void> Function() action,
      ) async {
    if (isClosed || state.isLoading) return;

    emit(
      const AuthState.loading(
        operation: AuthOperation.email,
      ),
    );

    try {
      await action();

      if (isClosed) return;

      emit(const AuthState.success());
    } on AuthFailure catch (failure) {
      if (isClosed) return;

      emit(AuthState.failure(failure.type));
    } catch (_) {
      if (isClosed) return;

      emit(
        const AuthState.failure(
          AuthFailureType.unknown,
        ),
      );
    }
  }
}
