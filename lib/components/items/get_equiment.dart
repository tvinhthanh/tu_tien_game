import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// =========================
/// 🧩 GetEquiGame
/// =========================
/// Hiển thị item trong spritesheet 4×12 (1366×4094)
class GetEquiGame extends FlameGame with TapCallbacks {
  @override
  Color backgroundColor() => const Color(0x00000000);
  final String? initialKey;
  final String spriteAsset = 'items/FullItem.png';
  final int cols = 4;
  final int rows = 12;

  SpriteComponent? _centerSprite;
  SpriteComponent? _backgroundSprite;
  ui.Image? _image;
  ui.Image? _backgroundImage;

  GetEquiGame([this.initialKey]);

  @override
  Future<void> onLoad() async {
    debugPrint('🔵 Loading GetEquiGame...');
    try {
      // Load hình chính
      _image = await images.load(spriteAsset);

      // Tạo sprite icon
      final sprite = await _loadSpriteByKey(initialKey ?? 'sword_basic');
      _centerSprite = SpriteComponent(
        sprite: sprite,
        size: Vector2.all(140),
        anchor: Anchor.center,
      );
      add(_centerSprite!);
    } catch (e, st) {
      debugPrint('❌ Error loading GetEquiGame: $e\n$st');
    }
  }

  /// Đổi icon theo key (ví dụ 'robe_blue')
  Future<void> showItem(String key) async {
    final coords = GetEqui.getCoords(key);
    if (coords == null) {
      debugPrint('⚠️ Item not found: $key');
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
    final coords = GetEqui.getCoords(key);
    if (coords != null) {
      debugPrint('🔹 Load item "$key" at (${coords.item1}, ${coords.item2})');
      return _spriteFromGrid(_image!, coords.item1, coords.item2);
    } else {
      return _spriteFromGrid(_image!, 1, 1);
    }
  }

  /// Cắt sprite từ grid (4×12)
  Sprite _spriteFromGrid(ui.Image image, int gridX, int gridY) {
    final cellW = image.width / cols;
    final cellH = image.height / rows;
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
/// 🧭 GetEqui – Map item → grid position
/// =========================
class GetEqui {
  static Map<String, Tuple2<int, int>> spriteMap() {
    final m = <String, Tuple2<int, int>>{
      // === Row 1 – Kiếm ===
      'sword_basic': Tuple2(1, 1),
      'sword_green': Tuple2(2, 1),
      'sword_silver': Tuple2(3, 1),
      'sword_emerald': Tuple2(4, 1),

      // === Row 2 – Áo/giáp ===
      'robe_brown': Tuple2(1, 2),
      'robe_blue': Tuple2(2, 2),
      'robe_white': Tuple2(3, 2),
      'armor_dark': Tuple2(4, 2),

      // === Row 3 – Giày ===
      'boots_bronze': Tuple2(1, 3),
      'boots_silver': Tuple2(2, 3),
      'boots_gold': Tuple2(3, 3),
      'boots_divine': Tuple2(4, 3),

      // === Row 4 – Cung / Trảo ===
      'bow_wood': Tuple2(1, 4),
      'claw_light': Tuple2(2, 4),
      'claw_dark': Tuple2(3, 4),
      'claw_fire': Tuple2(4, 4),

      // === Row 5 – Pháp trận / Biểu tượng ===
      'symbol_water': Tuple2(1, 5),
      'circle_gold': Tuple2(2, 5),
      'lotus_green': Tuple2(3, 5),
      'crest_firebird': Tuple2(4, 5),

      // === Row 6 – Nguyên tố ===
      'orb_blue': Tuple2(1, 6),
      'orb_fire': Tuple2(2, 6),
      'orb_wind': Tuple2(3, 6),
      'orb_leaf': Tuple2(4, 6),

      // === Row 7 – Song kiếm / Rồng / Xoáy / Búa ===
      'cross_swords': Tuple2(1, 7),
      'dragon_red': Tuple2(2, 7),
      'vortex_purple': Tuple2(3, 7),
      'hammer_light': Tuple2(4, 7),

      // === Row 8 – Ấn / Pha lê / Cầu đen / Sét ===
      'sigil_moon': Tuple2(1, 8),
      'crystal_blue': Tuple2(2, 8),
      'orb_black': Tuple2(3, 8),
      'orb_lightning': Tuple2(4, 8),

      // === Row 9 – Ma thuật / Sét / Gai / Kiếm lửa ===
      'vortex_dark': Tuple2(1, 9),
      'light_bolt': Tuple2(2, 9),
      'thorn_green': Tuple2(3, 9),
      'sword_flame': Tuple2(4, 9),

      // === Row 10 – Kiếm vàng / Long đầu / Sóng / Phượng hiệu ===
      'sword_gold': Tuple2(1, 10),
      'dragon_head': Tuple2(2, 10),
      'wave_spirit': Tuple2(3, 10),
      'phoenix_mark': Tuple2(4, 10),

      // === Row 11 – Núi / Thụ / Thuỷ long / Phượng ===
      'mountain_fire': Tuple2(1, 11),
      'tree_spirit': Tuple2(2, 11),
      'water_dragon': Tuple2(3, 11),
      'phoenix': Tuple2(4, 11),

      // === Row 12 – Biểu tượng lớn ===
      'earth_rock': Tuple2(1, 12),
      'tree_ancient': Tuple2(2, 12),
      'wave_giant': Tuple2(3, 12),
      'phoenix_big': Tuple2(4, 12),
    };

    // Auto alias item_C_R
    for (var r = 1; r <= 12; r++) {
      for (var c = 1; c <= 4; c++) {
        m.putIfAbsent('item_${c}_$r', () => Tuple2(c, r));
      }
    }
    return m;
  }

  static Tuple2<int, int>? getCoords(String key) => spriteMap()[key];
}

/// Tuple helper
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  const Tuple2(this.item1, this.item2);
}
