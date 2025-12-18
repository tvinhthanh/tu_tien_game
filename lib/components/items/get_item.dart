import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';
import 'dart:ui' as ui;

/// Game hiển thị item từ spritesheet
class GetItemGame extends FlameGame with TapCallbacks {
  final String? initialItemKey;
  final String spriteAsset = 'items/FullIcon.png';
  final String backgroundAsset = 'items/NenIcon.png';
  final double tileSize = 512; // 2048 / 4 = 512, 2560 / 5 = 512

  SpriteComponent? _centerSprite;
  SpriteComponent? _backgroundSprite;
  ui.Image? _image;
  ui.Image? _backgroundImage;
  int _cols = 0;
  int _rows = 0;

  GetItemGame([this.initialItemKey]);

  @override
  Future<void> onLoad() async {
    debugPrint('🔵 Starting onLoad...');

    try {
      // Load spritesheet
      debugPrint('🔵 Loading spritesheet: $spriteAsset');
      _image = await images.load(spriteAsset);
      debugPrint('✅ Icon loaded: ${_image!.width}x${_image!.height}');

      // Load background
      debugPrint('🔵 Loading background: $backgroundAsset');
      _backgroundImage = await images.load(backgroundAsset);
      debugPrint(
        '✅ Background loaded: ${_backgroundImage!.width}x${_backgroundImage!.height}',
      );

      // Đọc thông tin sheet (4x5 nếu 2048x2560)
      final info = sheetInfo(_image!, tile: tileSize);
      _cols = info.cols;
      _rows = info.rows;

      debugPrint(
        'Image loaded: ${_image!.width}x${_image!.height}, '
        'Tile: $tileSize, Grid: $_cols x $_rows',
      );

      // Tạo background sprite
      debugPrint('🔵 Creating background sprite...');
      _backgroundSprite = SpriteComponent(
        sprite: Sprite(_backgroundImage!),
        size: Vector2.all(200),
        anchor: Anchor.center,
      );
      add(_backgroundSprite!);
      debugPrint('✅ Background sprite added');

      // Sprite mặc định
      debugPrint('🔵 Loading default sprite...');
      final defaultSprite = await _loadSpriteByKey(
        initialItemKey ?? "huyencanh",
      );

      // Component hiển thị sprite giữa màn hình (phía trên background)
      debugPrint('🔵 Creating icon sprite...');
      _centerSprite = SpriteComponent(
        sprite: defaultSprite,
        size: Vector2.all(140),
        anchor: Anchor.center,
      );
      add(_centerSprite!);
      debugPrint('✅ Icon sprite added');
    } catch (e, stackTrace) {
      debugPrint('❌ Error in GetItemGame.onLoad: $e');
      debugPrint('📍 Stack trace: $stackTrace');
    }

    debugPrint('🔵 onLoad completed');
  }

  /// Hiển thị item theo tên key
  Future<void> showItem(String itemKey) async {
    final coords = GetItem.getCoords(itemKey);
    if (coords != null) {
      await showTile(coords.item1, coords.item2);
    } else {
      debugPrint('⚠️ Item not found: $itemKey');
    }
  }

  /// Hiển thị ô (x,y) trong sheet
  Future<void> showTile(int x, int y) async {
    if (_image == null) return;

    try {
      if (x < 1 || x > _cols || y < 1 || y > _rows) {
        debugPrint('⚠️ Invalid position ($x,$y) (valid: 1-$_cols, 1-$_rows)');
        return;
      }

      // Cắt sprite sát viền (trimmed) để tránh khoảng trắng
      final sprite = await spriteAtImageTrimmed(
        _image!,
        gridX: x,
        gridY: y,
        tile: tileSize,
      );

      _centerSprite?.sprite = sprite;
      debugPrint('✅ Showing tile ($x,$y)');
    } catch (e) {
      debugPrint('❌ Error showTile($x,$y): $e');
    }
  }

  /// Lấy sprite theo tên item (nếu có, nếu không thì lấy (1,1))
  Future<Sprite> _loadSpriteByKey(String key) async {
    final coords = GetItem.getCoords(key);
    if (coords != null) {
      debugPrint('🔹 Load item: $key at (${coords.item1}, ${coords.item2})');
      return await spriteAtImageTrimmed(
        _image!,
        gridX: coords.item1,
        gridY: coords.item2,
        tile: tileSize,
      );
    } else {
      debugPrint('⚠️ Item not found: $key, use default (1,1)');
      return await spriteAtImageTrimmed(
        _image!,
        gridX: 1,
        gridY: 1,
        tile: tileSize,
      );
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    final center = canvasSize / 2;
    _backgroundSprite?.position = center;
    _centerSprite?.position = center;
  }
}

/// ==============================
/// 🧩 Helper class for sprite map
/// ==============================
class GetItem {
  /// Map tên item → tọa độ (gridX, gridY)
  /// Ảnh gốc: 2048×2560 → 4 cột × 5 hàng
  static Map<String, Tuple2<int, int>> spriteMap() {
    return {
      "kydanh": Tuple2(1, 1),
      "sukien": Tuple2(2, 1),
      "nhiemvu": Tuple2(3, 1),
      "tienbang": Tuple2(4, 1),
      "daolu": Tuple2(1, 2),
      "thuongthanh": Tuple2(2, 2),
      "sudo": Tuple2(3, 2),
      "giatoc": Tuple2(4, 2),
      "nhanvat": Tuple2(1, 3),
      "canco": Tuple2(2, 3),
      "congphap": Tuple2(3, 3),
      "tuido": Tuple2(4, 3),
      "gioivat": Tuple2(1, 4),
      "dongphu": Tuple2(2, 4),
      "lichluyen": Tuple2(3, 4),
      "vido": Tuple2(4, 4),
      "xephang": Tuple2(1, 5),
      "nguhanh": Tuple2(2, 5),
      "thanhtich": Tuple2(3, 5),
      "dietthu": Tuple2(4, 5),
    };
  }

  static Tuple2<int, int>? getCoords(String itemName) => spriteMap()[itemName];
}

/// Tuple helper
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  Tuple2(this.item1, this.item2);
}
