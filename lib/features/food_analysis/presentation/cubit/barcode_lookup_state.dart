import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';

enum BarcodeLookupStatus {
  initial,
  loading,
  success,
  notFound,
  invalidBarcode,
  unsupportedProduct,
  failure,
}

class BarcodeLookupState {
  final BarcodeLookupStatus status;
  final String barcode;
  final FoodItemEntity? food;
  final String? errorMessage;

  const BarcodeLookupState({
    this.status = BarcodeLookupStatus.initial,
    this.barcode = '',
    this.food,
    this.errorMessage,
  });

  bool get isLoading =>
      status == BarcodeLookupStatus.loading;

  bool get isSuccess =>
      status == BarcodeLookupStatus.success;

  bool get isNotFound =>
      status == BarcodeLookupStatus.notFound;

  bool get hasError =>
      status == BarcodeLookupStatus.failure ||
          status == BarcodeLookupStatus.invalidBarcode ||
          status == BarcodeLookupStatus.unsupportedProduct;
}
