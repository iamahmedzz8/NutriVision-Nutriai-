
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/features/weight/cubit/weight_state.dart';
import 'package:nutrivision/features/weight/domain/repositories/weight_repository.dart';
import 'package:nutrivision/features/weight/domain/usecases/add_weight_log_usecase.dart';
import 'package:nutrivision/features/weight/domain/usecases/get_weight_logs_usecase.dart';

class WeightCubit extends Cubit<WeightState> {
  final GetWeightLogsUsecase getWeightLogsUseCase;
  final AddWeightLogUsecase addWeightLogUseCase;

  int _requestId = 0;

  bool _isSaving = false;
  bool _isClosing = false;

  WeightCubit({
    required this.getWeightLogsUseCase,
    required this.addWeightLogUseCase,
  }) : super(const WeightInitial());

  bool _isActive(int requestId) {
    return !isClosed &&
        !_isClosing &&
        requestId == _requestId;
  }

  Future<void> loadWeightLogs() async {
    if (isClosed || _isClosing || _isSaving) {
      return;
    }

    final requestId = ++_requestId;

    emit(const WeightLoading());

    try {
      final repository =
          getWeightLogsUseCase.repository;

      final guard = repository is WeightSessionGuard
          ? repository as WeightSessionGuard
          : null;

      final uid = guard?.captureSession();

      final logs = await getWeightLogsUseCase();

      if (!_isActive(requestId)) return;

      if (guard != null && uid != null) {
        guard.ensureSession(uid);
      }

      emit(
        WeightLoaded(
          List.unmodifiable(logs),
        ),
      );
    } catch (_) {
      if (!_isActive(requestId)) return;

      emit(
        const WeightError(
          'Unable to load weight logs.',
        ),
      );
    }
  }

  Future<void> addWeightLog(
      double weightKg, {
        DateTime? loggedAt,
      }) async {
    if (isClosed || _isClosing || _isSaving) {
      return;
    }

    final requestId = ++_requestId;

    if (!weightKg.isFinite || weightKg <= 0) {
      emit(
        const WeightError(
          'Please enter a valid weight.',
        ),
      );

      return;
    }

    _isSaving = true;

    emit(const WeightSaving());

    try {
      final repository =
          addWeightLogUseCase.repository;

      final readRepository =
          getWeightLogsUseCase.repository;

      final guard = repository is WeightSessionGuard
          ? repository as WeightSessionGuard
          : null;

      final readGuard =
      readRepository is WeightSessionGuard
          ? readRepository as WeightSessionGuard
          : null;

      final uid = guard?.captureSession();
      final readUid = readGuard?.captureSession();

      if (uid != null &&
          readUid != null &&
          uid != readUid) {
        throw StateError(
          'Weight repository session mismatch.',
        );
      }

      await addWeightLogUseCase(
        weightKg,
        loggedAt ?? DateTime.now(),
      );

      if (!_isActive(requestId)) return;

      if (guard != null && uid != null) {
        guard.ensureSession(uid);
      }

      if (readGuard != null && readUid != null) {
        readGuard.ensureSession(readUid);
      }

      final logs = await getWeightLogsUseCase();

      if (!_isActive(requestId)) return;

      if (guard != null && uid != null) {
        guard.ensureSession(uid);
      }

      if (readGuard != null && readUid != null) {
        readGuard.ensureSession(readUid);
      }

      emit(
        WeightLoaded(
          List.unmodifiable(logs),
        ),
      );
    } catch (_) {
      if (!_isActive(requestId)) return;

      emit(
        const WeightError(
          'Unable to save or refresh weight logs.',
        ),
      );
    } finally {
      _isSaving = false;
    }
  }

  @override
  Future<void> close() {
    _isClosing = true;

    _requestId++;

    return super.close();
  }
}
