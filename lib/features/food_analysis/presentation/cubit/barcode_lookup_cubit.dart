import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/error/error_handler.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/get_food_by_barcode_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/barcode_lookup_state.dart';

class BarcodeLookupCubit extends Cubit<BarcodeLookupState> {
  final GetFoodByBarcodeUseCase getFoodByBarcodeUseCase;

  int _requestId = 0;

  BarcodeLookupCubit({
    required this.getFoodByBarcodeUseCase,
  }) : super(const BarcodeLookupState());

  Future<void> lookupBarcode(String barcode) async {
    if (isClosed || state.isLoading) return;

    final normalizedBarcode = barcode.trim();

    final currentRequestId = ++_requestId;

    if (!isValidBarcode(normalizedBarcode)) {
      emit(
        BarcodeLookupState(
          status: BarcodeLookupStatus.invalidBarcode,
          barcode: normalizedBarcode,
          errorMessage: 'Invalid product barcode.',
        ),
      );

      return;
    }

    emit(
      BarcodeLookupState(
        status: BarcodeLookupStatus.loading,
        barcode: normalizedBarcode,
      ),
    );

    try {
      final food = await getFoodByBarcodeUseCase(
        normalizedBarcode,
      );

      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      if (food == null) {
        emit(
          BarcodeLookupState(
            status: BarcodeLookupStatus.notFound,
            barcode: normalizedBarcode,
            errorMessage: 'Product was not found.',
          ),
        );

        return;
      }

      emit(
        BarcodeLookupState(
          status: BarcodeLookupStatus.success,
          barcode: normalizedBarcode,
          food: food,
        ),
      );
    } on FormatException {
      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      emit(
        BarcodeLookupState(
          status: BarcodeLookupStatus.unsupportedProduct,
          barcode: normalizedBarcode,
          errorMessage:
          'Product information is incomplete or unsupported.',
        ),
      );
    } on ErrorHandler catch (error) {
      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      emit(
        BarcodeLookupState(
          status: BarcodeLookupStatus.failure,
          barcode: normalizedBarcode,
          errorMessage: error.failure.message,
        ),
      );
    } catch (_) {
      if (!_isCurrentRequest(currentRequestId)) {
        return;
      }

      emit(
        BarcodeLookupState(
          status: BarcodeLookupStatus.failure,
          barcode: normalizedBarcode,
          errorMessage:
          'Unable to load product. Please try again.',
        ),
      );
    }
  }

  Future<void> retry() async {
    if (isClosed || state.isLoading) return;

    final barcode = state.barcode;

    if (barcode.isEmpty) return;

    await lookupBarcode(barcode);
  }

  void reset() {
    if (isClosed) return;

    _requestId++;

    emit(const BarcodeLookupState());
  }

  static bool isValidBarcode(String barcode) {
    final value = barcode.trim();

    const supportedLengths = {
      8,
      12,
      13,
      14,
    };

    if (!supportedLengths.contains(value.length) ||
        !RegExp(r'^[0-9]+$').hasMatch(value)) {
      return false;
    }

    // GTIN checksum validation.
    int sum = 0;
    int multiplier = 3;

    for (int i = value.length - 2; i >= 0; i--) {
      sum += int.parse(value[i]) * multiplier;

      multiplier = multiplier == 3 ? 1 : 3;
    }

    final expectedCheckDigit =
        (10 - (sum % 10)) % 10;

    final actualCheckDigit =
    int.parse(value[value.length - 1]);

    return expectedCheckDigit == actualCheckDigit;
  }

  bool _isCurrentRequest(int requestId) {
    return !isClosed && requestId == _requestId;
  }

  @override
  Future<void> close() {
    _requestId++;

    return super.close();
  }
}
