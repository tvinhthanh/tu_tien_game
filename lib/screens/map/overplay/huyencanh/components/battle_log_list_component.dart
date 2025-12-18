// import 'package:flame/components.dart';
// import 'package:flutter/foundation.dart';
// import 'package:tu_tien_game/models/combat/battle_log.dart';
// import 'battle_log_item_component.dart';

// class BattleLogListComponent extends PositionComponent with HasGameRef {
//   final List<BattleLog> items;
//   final double width;
//   final double rowHeight;
//   final int startIndex;

//   final String expIconKey;
//   final String spiritIconKey;
//   final String sectIconKey;

//   BattleLogListComponent({
//     required this.items,
//     required this.width,
//     this.rowHeight = 72,
//     this.startIndex = 0,
//     this.expIconKey = 'attack',
//     this.spiritIconKey = 'heart',
//     this.sectIconKey = 'sword',
//   }) {
//     final start = startIndex.clamp(0, items.length);
//     final rows = (items.length - start).clamp(0, items.length);
//     size = Vector2(width, rowHeight * rows);
//     anchor = Anchor.topLeft;
//   }

//   @override
//   Future<void> onLoad() async {
//     await super.onLoad();

//     try {
//       var y = 0.0;
//       for (var i = startIndex; i < items.length; i++) {
//         final row =
//             BattleLogItemComponent(
//                 data: items[i],
//                 width: width,
//                 height: rowHeight,
//                 expIconKey: expIconKey,
//                 spiritIconKey: spiritIconKey,
//                 sectIconKey: sectIconKey,
//               )
//               ..anchor = Anchor.topLeft
//               ..position = Vector2(0, y);

//         await add(row); // <-- quan trọng!
//         y += rowHeight;
//       }

//       debugPrint('✅ BattleLogListComponent: loaded ${items.length} rows.');
//     } catch (e) {
//       debugPrint('❌ Error loading BattleLogListComponent: $e');
//     }
//   }
// }
