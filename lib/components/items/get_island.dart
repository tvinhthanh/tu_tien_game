import 'dart:math' as math;

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';
import 'dart:ui' as ui;

/// Game hiển thị island từ spritesheet - tự động tính tileSize
class GetIslandGame extends FlameGame with TapCallbacks {
  final String? initialIslandKey;
  final String spriteAsset = 'map-item/DaoBay.png';
  final int gridCols = 4; // Số cột
  final int gridRows = 7; // Số hàng
  final Vector2? customSize;

  SpriteComponent? _centerSprite;
  ui.Image? _image;
  ui.Image? _backgroundImage;
  int _cols = 0;
  int _rows = 0;
  double _tileSize = 0; // ⚡ Tự động tính toán

  GetIslandGame([this.initialIslandKey, this.customSize]);

  @override
  Future<void> onLoad() async {
    debugPrint('🔵 Starting GetIslandGame onLoad...');

    try {
      // Load spritesheet
      debugPrint('🔵 Loading spritesheet: $spriteAsset');
      _image = await images.load(spriteAsset);
      debugPrint('✅ Island sheet loaded: ${_image!.width}x${_image!.height}');

      // ⚡ Tự động tính tileSize dựa trên kích thước ảnh thực tế
      _tileSize = _image!.width / gridCols;
      final calculatedRows = _image!.height / _tileSize;

      debugPrint('🔸 Calculated tileSize: $_tileSize');
      debugPrint(
        '🔸 Expected rows: $gridRows, Calculated rows: $calculatedRows',
      );

      // Đọc thông tin sheet
      final info = sheetInfo(_image!, tile: _tileSize);
      _cols = info.cols;
      _rows = info.rows;
      final spriteSize = customSize ?? Vector2.all(140);

      debugPrint(
        'Island sheet loaded: ${_image!.width}x${_image!.height}, '
        'Tile: $_tileSize, Grid: $_cols x $_rows',
      );

      // Sprite mặc định
      debugPrint('🔵 Loading default island sprite...');
      final defaultSprite = await _loadSpriteByKey(
        initialIslandKey ?? "bangtinh",
      );

      // Component hiển thị sprite giữa màn hình
      debugPrint('🔵 Creating island sprite...');
      _centerSprite = SpriteComponent(
        sprite: defaultSprite,
        size: spriteSize,
        anchor: Anchor.center,
      );
      add(_centerSprite!);
      debugPrint('✅ Island sprite added');
    } catch (e, stackTrace) {
      debugPrint('❌ Error in GetIslandGame.onLoad: $e');
      debugPrint('📍 Stack trace: $stackTrace');
    }

    debugPrint('🔵 GetIslandGame onLoad completed');
  }

  /// Hiển thị island theo tên key
  Future<void> showIsland(String islandKey) async {
    final coords = GetIsland.getCoords(islandKey);
    if (coords != null) {
      await showTile(coords.item1, coords.item2);
    } else {
      debugPrint('⚠️ Island not found: $islandKey');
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

      // Cắt sprite sát viền (trimmed)
      final sprite = await spriteAtImageTrimmed(
        _image!,
        gridX: x,
        gridY: y,
        tile: _tileSize, // ⚡ Dùng tileSize đã tính
      );

      _centerSprite?.sprite = sprite;
      debugPrint('✅ Showing island tile ($x,$y)');
    } catch (e) {
      debugPrint('❌ Error showTile($x,$y): $e');
    }
  }

  /// Lấy sprite theo tên island
  Future<Sprite> _loadSpriteByKey(String key) async {
    final coords = GetIsland.getCoords(key);
    if (coords != null) {
      debugPrint('🔹 Load island: $key at (${coords.item1}, ${coords.item2})');
      return await spriteAtImageTrimmed(
        _image!,
        gridX: coords.item1,
        gridY: coords.item2,
        tile: _tileSize, // ⚡ Dùng tileSize đã tính
      );
    } else {
      debugPrint('⚠️ Island not found: $key, use default (1,1)');
      return await spriteAtImageTrimmed(
        _image!,
        gridX: 1,
        gridY: 1,
        tile: _tileSize, // ⚡ Dùng tileSize đã tính
      );
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    final center = canvasSize / 2;
    _centerSprite?.position = center;

    if (customSize == null && _centerSprite != null) {
      final minDimension = math.min(canvasSize.x, canvasSize.y);
      _centerSprite!.size = Vector2.all(minDimension * 0.9);
    }
  }

  @override
  Color backgroundColor() => const Color(0x00000000);
}

// Phần còn lại giữ nguyên...
class GetIsland {
  static Map<String, Tuple2<int, int>> spriteMap() {
    return {
      // ===== Hàng 1 (Row 1) =====
      "bangtinh": Tuple2(1, 1),
      "kiemthien": Tuple2(2, 1),
      "dongxanh": Tuple2(3, 1),
      "hoadao": Tuple2(4, 1),
      // ===== Hàng 2 (Row 2) =====
      "thapvang": Tuple2(1, 2),
      "thaclon": Tuple2(2, 2),
      "cungdien": Tuple2(3, 2),
      "huyendao": Tuple2(4, 2),
      // ===== Hàng 3 (Row 3) =====
      "samac": Tuple2(1, 3),
      "trevang": Tuple2(2, 3),
      "trenho": Tuple2(3, 3),
      "kiemda": Tuple2(4, 3),
      // ===== Hàng 4 (Row 4) =====
      "hualua": Tuple2(1, 4),
      "caylon": Tuple2(2, 4),
      "nongdan": Tuple2(3, 4),
      "langnho": Tuple2(4, 4),
      // ===== Hàng 5 (Row 5) =====
      "nhavuon": Tuple2(1, 5),
      "caucau": Tuple2(2, 5),
      "daonho": Tuple2(3, 5),
      "rungthac": Tuple2(4, 5),
      // ===== Hàng 6 (Row 6) =====
      "chuaden": Tuple2(1, 6),
      "vuonhoa": Tuple2(2, 6),
      "duongxanh": Tuple2(3, 6),
      "kiemtim": Tuple2(4, 6),
      // ===== Hàng 7 (Row 7) =====
      "hotre": Tuple2(1, 7),
      "nongrang": Tuple2(2, 7),
      "rungxanh": Tuple2(3, 7),
      "kiemlinh": Tuple2(4, 7),
    };
  }

  static Tuple2<int, int>? getCoords(String islandName) =>
      spriteMap()[islandName];

  static List<String> getAllIslandKeys() => spriteMap().keys.toList();

  static bool isValidIslandKey(String key) => spriteMap().containsKey(key);

  static void printAllMappings() {
    debugPrint('=== GetIsland Sprite Mappings ===');
    for (final entry in spriteMap().entries) {
      debugPrint(
        '${entry.key} -> (${entry.value.item1}, ${entry.value.item2})',
      );
    }
  }
}

class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  Tuple2(this.item1, this.item2);

  @override
  String toString() => '($item1, $item2)';
}
