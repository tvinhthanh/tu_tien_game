import 'package:flutter_test/flutter_test.dart';
import 'package:tu_tien_game/utils/tu_luyen_system.dart';

void main() {
  group('Cultivation System Tests', () {
    late PlayerInfo player;
    late Item testItem;

    setUp(() {
      player = PlayerInfo(
        playerId: 'test_player',
        userId: 'Test User',
        tuVi: 1000,
        realm: 2,
        floor: 1,
      );

      testItem = Item(
        id: 'test_pill',
        name: 'Test Pill',
        quantity: 5,
        quality: 'cao',
        timeout: const Duration(seconds: 1),
        exp: 100,
      );
    });

    test('Player creation should initialize correctly', () {
      expect(player.playerId, 'test_player');
      expect(player.userId, 'Test User');
      expect(player.tuVi, 1000);
      expect(player.realm, 2);
      expect(player.floor, 1);
      expect(player.logs, isEmpty);
    });

    test('Item creation should initialize correctly', () {
      expect(testItem.id, 'test_pill');
      expect(testItem.name, 'Test Pill');
      expect(testItem.quantity, 5);
      expect(testItem.quality, 'cao');
      expect(testItem.exp, 100);
      expect(testItem.timeout, const Duration(seconds: 1));
    });

    test('Item quality level conversion should work correctly', () {
      expect(itemQualityLevel('thấp'), 1);
      expect(itemQualityLevel('trung'), 2);
      expect(itemQualityLevel('cao'), 3);
      expect(itemQualityLevel('tuyệt phẩm'), 4);
      expect(itemQualityLevel('unknown'), 1); // default case
    });

    test('Efficiency calculation should work correctly', () {
      // Test case: Player realm 2, item quality cao (level 3)
      // Difference: 3 - 2 = 1, should give 93-100% efficiency
      final efficiency = calculateEfficiency(player, testItem);
      expect(efficiency, greaterThanOrEqualTo(0.93));
      expect(efficiency, lessThanOrEqualTo(1.0));
    });

    test('Item usage should update player stats correctly', () {
      final initialTuVi = player.tuVi;
      final initialQuantity = testItem.quantity;

      useItem(player, testItem);

      expect(player.tuVi, greaterThan(initialTuVi));
      expect(testItem.quantity, initialQuantity - 1);
      expect(player.logs, isNotEmpty);
    });

    test('Item usage should not work when quantity is zero', () {
      testItem.quantity = 0;
      final initialTuVi = player.tuVi;

      useItem(player, testItem);

      expect(player.tuVi, initialTuVi);
      expect(player.logs, isEmpty);
    });

    test('Item usage should respect timeout', () {
      useItem(player, testItem);
      final tuViAfterFirstUse = player.tuVi;

      // Try to use immediately after (should fail due to timeout)
      useItem(player, testItem);

      expect(player.tuVi, tuViAfterFirstUse);
    });

    test('Cultivation with multiple items should work', () {
      final items = [
        testItem,
        Item(
          id: 'test_pill2',
          name: 'Test Pill 2',
          quantity: 2,
          quality: 'trung',
          timeout: const Duration(seconds: 1),
          exp: 50,
        ),
      ];

      final logs = cultivate(player, items);

      expect(logs, isNotEmpty);
      expect(player.tuVi, greaterThan(1000));
    });
  });

  group('Performance Tests', () {
    test('Large number of items should be processed efficiently', () {
      final player = PlayerInfo(
        playerId: 'perf_test',
        userId: 'Performance Test',
        tuVi: 0,
        realm: 1,
        floor: 1,
      );

      final items = List.generate(100, (index) => Item(
        id: 'item_$index',
        name: 'Item $index',
        quantity: 1,
        quality: 'cao',
        timeout: const Duration(milliseconds: 1),
        exp: 10,
      ));

      final stopwatch = Stopwatch()..start();
      cultivate(player, items);
      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should complete in <100ms
      expect(player.logs.length, 100);
    });
  });
}

