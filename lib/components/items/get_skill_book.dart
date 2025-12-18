import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// =========================
/// 🧩 GetSkillBook
/// =========================
/// Hiển thị bí kíp trong spritesheet 6×5 (3072×2560)
class GetSkillBookGame extends FlameGame with TapCallbacks {
  final String? initialKey;
  final String spriteAsset = 'items/BiKip.png';
  final int cols = 6;
  final int rows = 5;

  SpriteComponent? _centerSprite;
  SpriteComponent? _backgroundSprite;
  ui.Image? _image;
  ui.Image? _backgroundImage;

  GetSkillBookGame([this.initialKey]);

  @override
  Future<void> onLoad() async {
    debugPrint('🔵 Loading GetSkillBookGame...');
    try {
      // Load hình chính
      _image = await images.load(spriteAsset);
      debugPrint('✅ Loaded BiKip: ${_image!.width}×${_image!.height}');

      // Tạo sprite icon
      final sprite = await _loadSpriteByKey(initialKey ?? 'book_gray');
      _centerSprite = SpriteComponent(
        sprite: sprite,
        size: Vector2.all(140),
        anchor: Anchor.center,
      );
      add(_centerSprite!);
    } catch (e, st) {
      debugPrint('❌ Error loading GetSkillBookGame: $e\n$st');
    }
  }

  /// Đổi icon theo key (ví dụ 'book_purple')
  Future<void> showItem(String key) async {
    final coords = GetSkillBook.getCoords(key);
    if (coords == null) {
      debugPrint('⚠️ Skill book not found: $key');
      return;
    }
    await showTile(coords.item1, coords.item2);
  }

  /// Hiển thị sprite tại ô (x, y)
  Future<void> showTile(int x, int y) async {
    if (_image == null) return;

    try {
      final sprite = _spriteFromGrid(_image!, x, y);
      _centerSprite?.sprite = sprite;
      debugPrint('✅ Show tile ($x,$y)');
    } catch (e) {
      debugPrint('❌ Error showTile($x,$y): $e');
    }
  }

  /// Lấy sprite theo key (nếu không có thì dùng (1,1))
  Future<Sprite> _loadSpriteByKey(String key) async {
    final coords = GetSkillBook.getCoords(key);
    if (coords != null) {
      debugPrint(
        '🔹 Load skill book "$key" at (${coords.item1}, ${coords.item2})',
      );
      return _spriteFromGrid(_image!, coords.item1, coords.item2);
    } else {
      return _spriteFromGrid(_image!, 1, 1);
    }
  }

  /// Cắt sprite từ grid (6×5)
  Sprite _spriteFromGrid(ui.Image image, int gridX, int gridY) {
    final cellW = image.width / cols; // 3072 / 6 = 512
    final cellH = image.height / rows; // 2560 / 5 = 512
    final dx = (gridX - 1) * cellW;
    final dy = (gridY - 1) * cellH;

    // Cắt sát viền tránh bleed
    return Sprite(
      image,
      srcPosition: Vector2(dx + 0.5, dy + 0.5),
      srcSize: Vector2(cellW - 1, cellH - 1),
    );
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final center = size / 2;
    _backgroundSprite?.position = center;
    _centerSprite?.position = center;
  }
}

/// =========================
/// 🧭 GetSkillBook – Map bí kíp → grid position
/// =========================
class GetSkillBook {
  static Map<String, Tuple2<int, int>> spriteMap() {
    final m = <String, Tuple2<int, int>>{
      // === Row 1 – Sách/Cuộn xám & tím ===
      'book_gray': Tuple2(1, 1),
      'scroll_brown': Tuple2(2, 1),
      'card_green': Tuple2(3, 1),
      'book_purple': Tuple2(4, 1),
      'book_gold': Tuple2(5, 1),
      'book_red': Tuple2(6, 1),

      // === Row 2 – Sách/Cuộn hồng & xanh ===
      'book_arrow': Tuple2(1, 2),
      'scroll_pink': Tuple2(2, 2),
      'card_green2': Tuple2(3, 2),
      'book_green': Tuple2(4, 2),
      'book_gold2': Tuple2(5, 2),
      'book_brown': Tuple2(6, 2),

      // === Row 3 – Sách/Cuộn với hiệu ứng ===
      'book_ritual': Tuple2(1, 3),
      'scroll_vine': Tuple2(2, 3),
      'card_blue': Tuple2(3, 3),
      'book_blue': Tuple2(4, 3),
      'book_purple2': Tuple2(5, 3),
      'book_black': Tuple2(6, 3),

      // === Row 4 – Sách/Cuộn lửa & đặc biệt ===
      'book_seal': Tuple2(1, 4),
      'scroll_fire': Tuple2(2, 4),
      'card_red': Tuple2(3, 4),
      'book_brown2': Tuple2(4, 4),
      'book_flame': Tuple2(5, 4),
      'book_water': Tuple2(6, 4),

      // === Row 5 – Sách/Cuộn vàng & xanh ===
      'book_metal': Tuple2(1, 5),
      'scroll_light': Tuple2(2, 5),
      'card_pink': Tuple2(3, 5),
      'book_purple3': Tuple2(4, 5),
      'book_nature': Tuple2(5, 5),
      'book_ice': Tuple2(6, 5),
    };

    // Auto alias item_C_R
    for (var r = 1; r <= 5; r++) {
      for (var c = 1; c <= 6; c++) {
        m.putIfAbsent('item_${c}_$r', () => Tuple2(c, r));
      }
    }
    return m;
  }

  static Tuple2<int, int>? getCoords(String key) => spriteMap()[key];

  static List<String> getAllKeys() => spriteMap().keys.toList();

  static bool isValidKey(String key) => spriteMap().containsKey(key);
}

/// Tuple helper
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  const Tuple2(this.item1, this.item2);
}
