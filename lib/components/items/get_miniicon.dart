import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';

/// Game hiển thị mini icon từ spritesheet 1420x900 (5x3)
class GetMiniIconGame extends FlameGame with TapCallbacks {
  final String? initialIconKey;
  final String spriteAsset =
      'items/IconMini.png'; // Đường dẫn tới file icon sheet
  final double tileWidth = 284; // 1420 / 5 = 284
  final double tileHeight = 300; // 900 / 3 = 300

  SpriteComponent? _centerSprite;
  ui.Image? _image;
  int _cols = 5;
  int _rows = 3;

  GetMiniIconGame([this.initialIconKey]);

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    try {
      // Load spritesheet
      _image = await images.load(spriteAsset);

      debugPrint(
        'Mini Icon sheet loaded: ${_image!.width}x${_image!.height}\n'
        'Tile: ${tileWidth}x$tileHeight, Grid: $_cols x $_rows',
      );

      // Load icon mặc định
      final defaultSprite = await _loadSpriteByKey(initialIconKey ?? "icon1");

      // Component hiển thị sprite giữa màn hình
      _centerSprite = SpriteComponent(
        sprite: defaultSprite,
        size: Vector2(60, 60), // Kích thước hiển thị nhỏ gọn
        anchor: Anchor.center,
      );
      add(_centerSprite!);
    } catch (e) {
      debugPrint('❌ Error in GetMiniIconGame.onLoad: $e');
    }
  }

  /// Hiển thị icon theo tên key
  Future<void> showIcon(String iconKey) async {
    try {
      final sprite = await _loadSpriteByKey(iconKey);
      _centerSprite?.sprite = sprite;
      debugPrint('✅ Showing icon: $iconKey');
    } catch (e) {
      debugPrint('❌ Error showing icon $iconKey: $e');
    }
  }

  /// Lấy sprite theo tên icon
  Future<Sprite> _loadSpriteByKey(String key) async {
    final coords = GetMiniIcon.getCoords(key);
    if (coords != null && _image != null) {
      debugPrint('🔹 Load icon: $key at (${coords.item1}, ${coords.item2})');

      // Sử dụng spriteAtImageRect cho tiles có kích thước khác nhau
      return await spriteAtImageRect(
        _image!,
        gridX: coords.item1,
        gridY: coords.item2,
        tileWidth: tileWidth,
        tileHeight: tileHeight,
      );
    } else {
      debugPrint('⚠️ Icon not found: $key, use default');
      return await spriteAtImageRect(
        _image!,
        gridX: 1,
        gridY: 1,
        tileWidth: tileWidth,
        tileHeight: tileHeight,
      );
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    _centerSprite?.position = canvasSize / 2;
  }
}

/// ==============================
/// 🧩 Helper class for mini icon sprite map
/// ==============================
class GetMiniIcon {
  /// Map tên icon → tọa độ (gridX, gridY) trong grid 5x3
  /// Grid layout:
  /// (1,1) (2,1) (3,1) (4,1) (5,1)
  /// (1,2) (2,2) (3,2) (4,2) (5,2)
  /// (1,3) (2,3) (3,3) (4,3) (5,3)
  static Map<String, Tuple2<int, int>> spriteMap() {
    return {
      // Hàng 1 (Row 1)
      "attack": Tuple2(1, 1), // Crossed swords
      "swords": Tuple2(2, 1), // Sword with circle
      "heart": Tuple2(3, 1), // Heart with flame
      "yinyang": Tuple2(4, 1), // Yin Yang
      "clockflame": Tuple2(5, 1), // Arrow in circle
      // Hàng 2 (Row 2)
      "tam": Tuple2(1, 2), // Gear icon
      "settings": Tuple2(2, 2), // Timer/clock icon
      "in&out": Tuple2(3, 2), // Puzzle piece
      "puzzle": Tuple2(4, 2), // Bell
      "back": Tuple2(5, 2), // Shield
      // Hàng 3 (Row 3)
      "bell": Tuple2(1, 3), // Plus/cross
      "swordsoutline": Tuple2(2, 3), // Circle
      "shieldoutline": Tuple2(3, 3), // Hammer
      "outlinepointer": Tuple2(4, 3), // Potion bottle
      "empty": Tuple2(5, 3), // Empty slot
      // Aliases - tên tiếng việt
      // "kiem": Tuple2(1, 1), // Kiếm
      // "tiem": Tuple2(2, 1), // Tiềm
      // "tim": Tuple2(3, 1), // Tim
      // "dualluong": Tuple2(4, 1), // Âm dương
      // "ten": Tuple2(5, 1), // Tên
      // "caidat": Tuple2(1, 2), // Cài đặt
      // "dongho": Tuple2(2, 2), // Đồng hồ
      // "ghephinh": Tuple2(3, 2), // Ghép hình
      // "chuong": Tuple2(4, 2), // Chuông
      // "khien": Tuple2(5, 2), // Khiên
      // "cong": Tuple2(1, 3), // Cộng
      // "vong": Tuple2(2, 3), // Vòng
      // "bua": Tuple2(3, 3), // Búa
      // "binh": Tuple2(4, 3), // Bình
      // "trong": Tuple2(5, 3), // Trống
    };
  }

  /// Lấy tọa độ từ tên icon
  static Tuple2<int, int>? getCoords(String iconName) => spriteMap()[iconName];

  /// Lấy danh sách tất cả icon keys
  static List<String> getAllIconKeys() => spriteMap().keys.toList();

  /// Kiểm tra icon key có tồn tại không
  static bool isValidIconKey(String key) => spriteMap().containsKey(key);

  /// Debug: In ra tất cả mapping
  static void printAllMappings() {
    debugPrint('=== GetMiniIcon Sprite Mappings ===');
    for (final entry in spriteMap().entries) {
      debugPrint(
        '${entry.key} -> (${entry.value.item1}, ${entry.value.item2})',
      );
    }
  }
}

/// Tuple helper
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  Tuple2(this.item1, this.item2);

  @override
  String toString() => '($item1, $item2)';
}

/// Helper function để load sprite với kích thước tile khác nhau
Future<Sprite> spriteAtImageRect(
  ui.Image image, {
  required int gridX,
  required int gridY,
  required double tileWidth,
  required double tileHeight,
}) async {
  final srcX = (gridX - 1) * tileWidth;
  final srcY = (gridY - 1) * tileHeight;

  final srcRect = Rect.fromLTWH(srcX, srcY, tileWidth, tileHeight);

  return Sprite(
    image,
    srcPosition: Vector2(srcX, srcY),
    srcSize: Vector2(tileWidth, tileHeight),
  );
}
