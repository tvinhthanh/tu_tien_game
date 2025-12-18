// import 'package:flame/components.dart';

// class ScreenHost extends PositionComponent {
//   PositionComponent? _current;

//   ScreenHost({required Vector2 size, Vector2? position}) {
//     this.size = size;
//     this.position = position ?? Vector2.zero();
//     priority = 0; // nằm trên background
//   }

//   Future<void> setScreen(PositionComponent next) async {
//     // đảm bảo kích thước/position của màn con khớp khung
//     next
//       ..size = size
//       ..position = Vector2.zero()
//       ..priority = 0;

//     if (_current != null && _current!.parent == this) {
//       _current!.removeFromParent();
//     }
//     await add(next);
//     _current = next;
//   }
// }
