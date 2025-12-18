import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';

/// Game hiển thị linh đài từ 2 tấm spritesheet
class GetPlatformGame extends FlameGame with TapCallbacks {
  final String? initialPlatformKey;
  final String spriteAsset1 = 'map-item/BeNgoi1.png'; // Tấm 1: linhdai 1-4
  final String spriteAsset2 = 'map-item/BeNgoi2.png'; // Tấm 2: linhdai 5-8
  final double tileSize = 512; // 2000 / 2 = 1000

  SpriteComponent? _centerSprite;
  ui.Image? _image1;
  ui.Image? _image2;
  int _cols = 2;
  int _rows = 2;

  GetPlatformGame([this.initialPlatformKey]);

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    try {
      // Load cả 2 tấm spritesheet
      _image1 = await images.load(spriteAsset1);
      _image2 = await images.load(spriteAsset2);

      debugPrint(
        'Platform images loaded:\n'
        '  Sheet1: ${_image1!.width}x${_image1!.height}\n'
        '  Sheet2: ${_image2!.width}x${_image2!.height}\n'
        '  Tile: $tileSize, Grid: $_cols x $_rows each',
      );

      // Load sprite mặc định
      final defaultSprite = await _loadSpriteByKey(
        initialPlatformKey ?? "linhdai1",
      );

      // Component hiển thị sprite giữa màn hình
      _centerSprite = SpriteComponent(
        sprite: defaultSprite,
        size: Vector2.all(250), // Kích thước hiển thị
        anchor: Anchor.center,
      );
      add(_centerSprite!);
    } catch (e) {
      debugPrint('❌ Error in GetPlatformGame.onLoad: $e');
    }
  }

  /// Hiển thị linh đài theo tên key
  Future<void> showPlatform(String platformKey) async {
    try {
      final sprite = await _loadSpriteByKey(platformKey);
      _centerSprite?.sprite = sprite;
      debugPrint('✅ Showing platform: $platformKey');
    } catch (e) {
      debugPrint('❌ Error showing platform $platformKey: $e');
    }
  }

  /// Lấy sprite theo tên linh đài từ 2 tấm sheet
  Future<Sprite> _loadSpriteByKey(String key) async {
    final data = GetPlatform.getPlatformData(key);
    if (data != null) {
      final image = data.sheetNumber == 1 ? _image1 : _image2;
      if (image == null) {
        debugPrint('⚠️ Image not loaded for sheet ${data.sheetNumber}');
        return await spriteAtImageTrimmed(
          _image1!,
          gridX: 1,
          gridY: 1,
          tile: tileSize,
        );
      }

      debugPrint(
        '🔹 Load $key from Sheet${data.sheetNumber} at (${data.x}, ${data.y})',
      );
      return await spriteAtImageTrimmed(
        image,
        gridX: data.x,
        gridY: data.y,
        tile: tileSize,
      );
    } else {
      debugPrint('⚠️ Platform not found: $key, use default');
      return await spriteAtImageTrimmed(
        _image1!,
        gridX: 1,
        gridY: 1,
        tile: tileSize,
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
/// 🧩 Helper class for platform sprite map
/// ==============================
class GetPlatform {
  /// Map tên linh đài → thông tin (sheet, x, y)
  /// Sheet 1 (2000×1652): linhdai1-4
  /// Sheet 2 (2000×1652): linhdai5-8
  static Map<String, PlatformData> spriteMap() {
    return {
      // Sheet 1 - Linh đài 1-4
      "linhdai1": PlatformData(1, 1, 1), // Sheet 1, vị trí (1,1)
      "linhdai2": PlatformData(1, 2, 1), // Sheet 1, vị trí (2,1)
      "linhdai3": PlatformData(1, 1, 2), // Sheet 1, vị trí (1,2)
      "linhdai4": PlatformData(1, 2, 2), // Sheet 1, vị trí (2,2)
      // Sheet 2 - Linh đài 5-8
      "linhdai5": PlatformData(2, 1, 1), // Sheet 2, vị trí (1,1)
      "linhdai6": PlatformData(2, 2, 1), // Sheet 2, vị trí (2,1)
      "linhdai7": PlatformData(2, 1, 2), // Sheet 2, vị trí (1,2)
      "linhdai8": PlatformData(2, 2, 2), // Sheet 2, vị trí (2,2)
    };
  }

  static PlatformData? getPlatformData(String platformName) =>
      spriteMap()[platformName];
}

/// Thông tin vị trí linh đài
class PlatformData {
  final int sheetNumber; // 1 hoặc 2
  final int x; // cột (1-2)
  final int y; // hàng (1-2)

  PlatformData(this.sheetNumber, this.x, this.y);
}

/// Tuple helper
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  Tuple2(this.item1, this.item2);
}
