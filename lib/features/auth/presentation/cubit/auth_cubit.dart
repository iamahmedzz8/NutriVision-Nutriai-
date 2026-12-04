import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState.initial());

  final AuthRepository _repository;

  Future<void> signIn({
    required String email,
    required String password,
  }) {
    return _run(
          () => _repository.signIn(email: email, password: password),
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

  Future<void> _run(Future<void> Function() action) async {
    if (state.status == AuthStatus.loading) return; // block double taps

    emit(const AuthState.loading());
    try {
      await action();
      if (isClosed) return;
      emit(const AuthState.success());
    } on AuthFailure catch (f) {
      if (isClosed) return;
      emit(AuthState.failure(f.type));
    } catch (_) {
      if (isClosed) return;
      emit(const AuthState.failure(AuthFailureType.unknown));
    }
  }
}