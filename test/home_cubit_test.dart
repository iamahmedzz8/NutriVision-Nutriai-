import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';

class FakeMeals implements HomeMealsSource {
  final controller = StreamController<List<MealEntity>>();
  DateTime? lastStart;
  DateTime? lastEnd;

  @override
  Stream<List<MealEntity>> watchMealsByDateRange(
    DateTime startUtc,
    DateTime endUtc,
  ) {
    lastStart = startUtc;
    lastEnd = endUtc;
    return controller.stream;
  }
}

class FakeWater implements HomeWaterSource {
  final controller = StreamController<int>();
  String? lastDayId;
  int total = 0;

  @override
  Stream<int> watchWater(String dayId) {
    lastDayId = dayId;
    return controller.stream;
  }

  @override
  Future<int> addWater(String dayId, int deltaMl) async {
    total = (total + deltaMl).clamp(0, 20000).toInt();
    controller.add(total);
    return total;
  }
}

MealEntity _meal(String id) => MealEntity(
      id: id,
      name: 'Test',
      mealType: 'Lunch',
      timeLabel: '1:00 PM',
      emoji: 'x',
      items: const [],
    );

void main() {
  group('HomeCubit.dayRangeUtc', () {
    test('range is half-open and exactly one local day', () {
      final local = DateTime(2026, 12, 4, 23, 59);
      final (start, end) = HomeCubit.dayRangeUtc(local);

      expect(start, DateTime(2026, 12, 4).toUtc());
      expect(end, DateTime(2026, 12, 5).toUtc());
      expect(end.isAfter(start), isTrue);
    });

    test('works across month and year boundary', () {
      final (start, end) = HomeCubit.dayRangeUtc(DateTime(2026, 12, 31, 12));
      expect(start, DateTime(2026, 12, 31).toUtc());
      expect(end, DateTime(2027, 1, 1).toUtc());
    });
  });

  group('HomeCubit.dayId', () {
    test('formats as YYYY-MM-DD', () {
      expect(HomeCubit.dayId(DateTime(2026, 1, 5)), '2026-01-05');
    });
  });

  group('HomeCubit streams', () {
    late FakeMeals meals;
    late FakeWater water;
    late HomeCubit cubit;

    setUp(() {
      meals = FakeMeals();
      water = FakeWater();
      cubit = HomeCubit(
        mealsSource: meals,
        waterSource: water,
        now: () => DateTime(2026, 12, 4, 10),
      );
    });

    tearDown(() async {
      await cubit.close();
      unawaited(meals.controller.close());
      unawaited(water.controller.close());
    });

    test('starts in loading', () {
      expect(cubit.state.status, HomeStatus.loading);
    });

    test('empty list -> empty status', () async {
      cubit.start();
      meals.controller.add([]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, HomeStatus.empty);
    });

    test('meals -> success', () async {
      cubit.start();
      meals.controller.add([_meal('a')]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.meals.length, 1);
    });

    test('queries the local day as UTC half-open range', () async {
      cubit.start();

      await Future<void>.delayed(Duration.zero);

      expect(meals.lastStart, DateTime(2026, 12, 4).toUtc());
      expect(meals.lastEnd, DateTime(2026, 12, 5).toUtc());
      expect(water.lastDayId, '2026-12-04');
    });

    test('meals stream error -> error status', () async {
      cubit.start();
      meals.controller.addError(Exception('boom'));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, HomeStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
    });

    test('water never goes below zero', () async {
      cubit.start();
      await cubit.addWater(-500);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.waterMl, 0);
    });

    test('addWater updates state through the stream', () async {
      cubit.start();
      await cubit.addWater(250);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.waterMl, 250);
    });

    test('stop() cancels subscriptions', () async {
      cubit.start();

      await Future<void>.delayed(Duration.zero);

      expect(meals.controller.hasListener, isTrue);
      expect(water.controller.hasListener, isTrue);

      await cubit.stop();

      expect(meals.controller.hasListener, isFalse);
      expect(water.controller.hasListener, isFalse);
    });
  });
}




