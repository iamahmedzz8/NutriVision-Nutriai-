
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/domain/repositories/food_repository.dart';
import 'package:nutrivision/features/food_analysis/domain/usecases/get_food_by_barcode_usecase.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/barcode_lookup_cubit.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/barcode_lookup_state.dart';

class FakeFoodRepository implements FoodRepository {
  int callCount = 0;
  String? lastBarcode;

  Future<FoodItemEntity?> Function(String barcode)?
  onLookup;

  @override
  Future<FoodItemEntity?> getFoodByBarcode(
      String barcode,
      ) async {
    callCount++;
    lastBarcode = barcode;

    return await onLookup?.call(barcode);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  const validBarcode = '3017620422003';
  const secondBarcode = '6223001360056';

  const testFood = FoodItemEntity(
    id: 'off_3017620422003',
    name: 'Nutella',
    preparation: '',
    emoji: '🍫',
    category: 'Chocolate',
    servingLabel: '100g serving',
    defaultServingGrams: 100,
    caloriesPer100g: 539,
    proteinPer100g: 6.3,
    carbsPer100g: 57.5,
    fatPer100g: 30.9,
    source: FoodSource.openFoodFacts,
    barcode: validBarcode,
  );

  late FakeFoodRepository repository;
  late BarcodeLookupCubit cubit;

  setUp(() {
    repository = FakeFoodRepository();

    cubit = BarcodeLookupCubit(
      getFoodByBarcodeUseCase:
      GetFoodByBarcodeUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  group('Barcode Validation', () {
    test('accepts supported valid GTIN formats', () {
      const barcodes = [
        '96385074',       // EAN-8
        '036000291452',   // UPC-A
        validBarcode,     // EAN-13
        '10012345678902', // GTIN-14
      ];

      for (final barcode in barcodes) {
        expect(
          BarcodeLookupCubit.isValidBarcode(barcode),
          isTrue,
          reason: 'Expected valid barcode: $barcode',
        );
      }
    });

    test('rejects invalid barcode formats', () {
      const barcodes = [
        '',
        '12345',
        'abcdefgh',
        '301762042200A',
        '3017620422004',
        '123456789012345',
      ];

      for (final barcode in barcodes) {
        expect(
          BarcodeLookupCubit.isValidBarcode(barcode),
          isFalse,
          reason: 'Expected invalid barcode: $barcode',
        );
      }
    });

    test('accepts valid barcode with surrounding spaces', () {
      expect(
        BarcodeLookupCubit.isValidBarcode(
          '  $validBarcode  ',
        ),
        isTrue,
      );
    });
  });

  group('Barcode Lookup States', () {
    test('starts with initial state', () {
      expect(
        cubit.state.status,
        BarcodeLookupStatus.initial,
      );

      expect(cubit.state.barcode, isEmpty);
      expect(cubit.state.food, isNull);
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('emits loading then success for existing product',
            () async {
          repository.onLookup = (_) async => testFood;

          final emittedStates = expectLater(
            cubit.stream,
            emitsInOrder([
              isA<BarcodeLookupState>().having(
                    (state) => state.status,
                'status',
                BarcodeLookupStatus.loading,
              ),
              isA<BarcodeLookupState>().having(
                    (state) => state.status,
                'status',
                BarcodeLookupStatus.success,
              ),
            ]),
          );

          await cubit.lookupBarcode(validBarcode);
          await emittedStates;

          expect(cubit.state.isSuccess, isTrue);
          expect(cubit.state.food, same(testFood));
          expect(cubit.state.barcode, validBarcode);
          expect(cubit.state.errorMessage, isNull);
          expect(repository.callCount, 1);
        });

    test('normalizes barcode before repository lookup',
            () async {
          repository.onLookup = (_) async => testFood;

          await cubit.lookupBarcode('  $validBarcode  ');

          expect(repository.lastBarcode, validBarcode);
          expect(cubit.state.barcode, validBarcode);
          expect(cubit.state.isSuccess, isTrue);
        });

    test('rejects invalid barcode without repository call',
            () async {
          await cubit.lookupBarcode('12345');

          expect(
            cubit.state.status,
            BarcodeLookupStatus.invalidBarcode,
          );

          expect(cubit.state.hasError, isTrue);
          expect(cubit.state.food, isNull);
          expect(cubit.state.errorMessage, isNotNull);
          expect(repository.callCount, 0);
        });

    test('emits notFound for missing product', () async {
      repository.onLookup = (_) async => null;

      await cubit.lookupBarcode(validBarcode);

      expect(
        cubit.state.status,
        BarcodeLookupStatus.notFound,
      );

      expect(cubit.state.isNotFound, isTrue);
      expect(cubit.state.food, isNull);
      expect(cubit.state.errorMessage, isNotNull);
      expect(repository.callCount, 1);
    });

    test('emits unsupportedProduct for incomplete data',
            () async {
          repository.onLookup = (_) async {
            throw const FormatException(
              'Missing nutrition data',
            );
          };

          await cubit.lookupBarcode(validBarcode);

          expect(
            cubit.state.status,
            BarcodeLookupStatus.unsupportedProduct,
          );

          expect(cubit.state.hasError, isTrue);
          expect(cubit.state.food, isNull);
          expect(cubit.state.errorMessage, isNotNull);
        });

    test('emits failure for unexpected repository error',
            () async {
          repository.onLookup = (_) async {
            throw Exception('Network request failed');
          };

          await cubit.lookupBarcode(validBarcode);

          expect(
            cubit.state.status,
            BarcodeLookupStatus.failure,
          );

          expect(cubit.state.hasError, isTrue);
          expect(cubit.state.food, isNull);

          expect(
            cubit.state.errorMessage,
            'Unable to load product. Please try again.',
          );
        });
  });

  group('Barcode Retry and Request Lifecycle', () {
    test('retries previous barcode after failure',
            () async {
          repository.onLookup = (_) async {
            throw Exception('Temporary failure');
          };

          await cubit.lookupBarcode(validBarcode);

          expect(
            cubit.state.status,
            BarcodeLookupStatus.failure,
          );

          repository.onLookup = (_) async => testFood;

          await cubit.retry();

          expect(repository.callCount, 2);
          expect(repository.lastBarcode, validBarcode);
          expect(cubit.state.isSuccess, isTrue);
          expect(cubit.state.food, same(testFood));
        });

    test('retry does nothing without previous barcode',
            () async {
          await cubit.retry();

          expect(repository.callCount, 0);

          expect(
            cubit.state.status,
            BarcodeLookupStatus.initial,
          );
        });

    test('ignores duplicate requests while loading',
            () async {
          final completer = Completer<FoodItemEntity?>();

          repository.onLookup = (_) => completer.future;

          final request = cubit.lookupBarcode(validBarcode);

          expect(cubit.state.isLoading, isTrue);

          await cubit.lookupBarcode(validBarcode);
          await cubit.lookupBarcode(secondBarcode);
          await cubit.retry();

          expect(repository.callCount, 1);
          expect(repository.lastBarcode, validBarcode);

          completer.complete(testFood);
          await request;

          expect(cubit.state.isSuccess, isTrue);
        });

    test('reset restores initial state', () async {
      repository.onLookup = (_) async => testFood;

      await cubit.lookupBarcode(validBarcode);

      expect(cubit.state.isSuccess, isTrue);

      cubit.reset();

      expect(
        cubit.state.status,
        BarcodeLookupStatus.initial,
      );

      expect(cubit.state.barcode, isEmpty);
      expect(cubit.state.food, isNull);
      expect(cubit.state.errorMessage, isNull);
    });

    test('ignores pending result after reset', () async {
      final completer = Completer<FoodItemEntity?>();

      repository.onLookup = (_) => completer.future;

      final request = cubit.lookupBarcode(validBarcode);

      expect(cubit.state.isLoading, isTrue);

      cubit.reset();

      completer.complete(testFood);

      await request;

      expect(
        cubit.state.status,
        BarcodeLookupStatus.initial,
      );

      expect(cubit.state.food, isNull);
    });

    test('old request cannot overwrite newer request',
            () async {
          final firstCompleter =
          Completer<FoodItemEntity?>();

          final secondCompleter =
          Completer<FoodItemEntity?>();

          repository.onLookup = (barcode) {
            return barcode == validBarcode
                ? firstCompleter.future
                : secondCompleter.future;
          };

          final firstRequest =
          cubit.lookupBarcode(validBarcode);

          cubit.reset();

          final secondRequest =
          cubit.lookupBarcode(secondBarcode);

          expect(repository.callCount, 2);

          secondCompleter.complete(null);
          await secondRequest;

          expect(cubit.state.isNotFound, isTrue);
          expect(cubit.state.barcode, secondBarcode);

          firstCompleter.complete(testFood);
          await firstRequest;

          expect(cubit.state.isNotFound, isTrue);
          expect(cubit.state.barcode, secondBarcode);
          expect(cubit.state.food, isNull);
        });

    test('ignores pending result after close', () async {
      final completer = Completer<FoodItemEntity?>();

      repository.onLookup = (_) => completer.future;

      final request = cubit.lookupBarcode(validBarcode);

      await cubit.close();

      completer.complete(testFood);

      await request;

      expect(cubit.isClosed, isTrue);
      expect(cubit.state.isSuccess, isFalse);
    });

    test('lookup does nothing after cubit is closed',
            () async {
          await cubit.close();

          await cubit.lookupBarcode(validBarcode);

          expect(repository.callCount, 0);
        });
  });
}
