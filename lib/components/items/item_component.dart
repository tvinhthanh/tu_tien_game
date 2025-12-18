import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Ô item vuông có nền bo góc + icon từ sprite sheet + (tuỳ chọn) badge mảnh ghép
class ItemTileComponent extends PositionComponent with HasGameRef {
  final String itemKey; // 👈 Key của item (vd: 'robe_brown', 'sword_green')
  final double cornerRadius; // bo góc tile
  final bool isFragment; // có phải mảnh ghép?
  final int? fragmentOwned; // số mảnh đã có
  final int? fragmentMax; // tổng mảnh

  // Sprites sẽ được load trong onLoad
  Sprite? _itemSprite;
  Sprite? _puzzleSprite;
  ui.Image? _itemImage;
  ui.Image? _iconImage;

  ItemTileComponent({
    required this.itemKey, // 👈 Chỉ cần truyền key
    Vector2? position,
    Vector2? size,
    this.cornerRadius = 16,
    this.isFragment = false,
    this.fragmentOwned,
    this.fragmentMax,
    Anchor anchor = Anchor.topLeft,
  }) : super(
         position: position ?? Vector2.zero(),
         size: size ?? Vector2.all(88),
         anchor: anchor,
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Load item image và cắt sprite theo key
    _itemImage = await gameRef.images.load('items/FullItem.png');
    _itemSprite = await _loadItemSprite(itemKey);

    // Nếu là fragment thì load puzzle icon
    if (isFragment) {
      _iconImage = await gameRef.images.load('items/IconMini.png');
      _puzzleSprite = await _loadPuzzleSprite();
    }
  }

  /// Load sprite của item theo key từ GetEqui
  Future<Sprite> _loadItemSprite(String key) async {
    // Giả sử đã có GetEqui.getCoords() ở đâu đó
    final coords = _getItemCoords(key);
    if (coords == null) {
      debugPrint('⚠️ Item not found: $key, using default');
      return _spriteFromGrid(1, 1);
    }
    return _spriteFromGrid(coords.$1, coords.$2);
  }

  /// Cắt sprite từ grid (4×12)
  Sprite _spriteFromGrid(int gridX, int gridY) {
    const cols = 4;
    const rows = 12;
    final cellW = _itemImage!.width / cols;
    final cellH = _itemImage!.height / rows;
    final dx = (gridX - 1) * cellW;
    final dy = (gridY - 1) * cellH;

    return Sprite(
      _itemImage!,
      srcPosition: Vector2(dx + 0.5, dy + 0.5),
      srcSize: Vector2(cellW - 1, cellH - 1),
    );
  }

  /// Load puzzle sprite từ GetMiniIcon
  Future<Sprite> _loadPuzzleSprite() async {
    // puzzle ở vị trí (4, 2) trong IconMini.png grid 5×3
    const gridX = 4;
    const gridY = 2;
    const tileWidth = 284.0; // 1420 / 5
    const tileHeight = 300.0; // 900 / 3
    final srcX = (gridX - 1) * tileWidth;
    final srcY = (gridY - 1) * tileHeight;

    return Sprite(
      _iconImage!,
      srcPosition: Vector2(srcX, srcY),
      srcSize: Vector2(tileWidth, tileHeight),
    );
  }

  /// Helper: Map item key → grid coords (import từ GetEqui nếu cần)
  (int, int)? _getItemCoords(String key) {
    final map = {
      'sword_basic': (1, 1),
      'sword_green': (2, 1),
      'sword_silver': (3, 1),
      'sword_emerald': (4, 1),

      // === Row 2 – Áo/giáp ===
      'robe_brown': (1, 2),
      'robe_blue': (2, 2),
      'robe_white': (3, 2),
      'armor_dark': (4, 2),

      // === Row 3 – Giày ===
      'boots_bronze': (1, 3),
      'boots_silver': (2, 3),
      'boots_gold': (3, 3),
      'boots_divine': (4, 3),

      // === Row 4 – Cung / Trảo ===
      'bow_wood': (1, 4),
      'claw_light': (2, 4),
      'claw_dark': (3, 4),
      'claw_fire': (4, 4),

      // === Row 5 – Pháp trận / Biểu tượng ===
      'symbol_water': (1, 5),
      'circle_gold': (2, 5),
      'lotus_green': (3, 5),
      'crest_firebird': (4, 5),

      // === Row 6 – Nguyên tố ===
      'orb_blue': (1, 6),
      'orb_fire': (2, 6),
      'orb_wind': (3, 6),
      'orb_leaf': (4, 6),

      // === Row 7 – Song kiếm / Rồng / Xoáy / Búa ===
      'cross_swords': (1, 7),
      'dragon_red': (2, 7),
      'vortex_purple': (3, 7),
      'hammer_light': (4, 7),

      // === Row 8 – Ấn / Pha lê / Cầu đen / Sét ===
      'sigil_moon': (1, 8),
      'crystal_blue': (2, 8),
      'orb_black': (3, 8),
      'orb_lightning': (4, 8),

      // === Row 9 – Ma thuật / Sét / Gai / Kiếm lửa ===
      'vortex_dark': (1, 9),
      'light_bolt': (2, 9),
      'thorn_green': (3, 9),
      'sword_flame': (4, 9),

      // === Row 10 – Kiếm vàng / Long đầu / Sóng / Phượng hiệu ===
      'sword_gold': (1, 10),
      'dragon_head': (2, 10),
      'wave_spirit': (3, 10),
      'phoenix_mark': (4, 10),

      // === Row 11 – Núi / Thụ / Thuỷ long / Phượng ===
      'mountain_fire': (1, 11),
      'tree_spirit': (2, 11),
      'water_dragon': (3, 11),
      'phoenix': (4, 11),

      // === Row 12 – Biểu tượng lớn ===
      'earth_rock': (1, 12),
      'tree_ancient': (2, 12),
      'wave_giant': (3, 12),
      'phoenix_big': (4, 12),
    };
    return map[key];
  }

  @override
  void render(Canvas canvas) {
    if (_itemSprite == null) return; // Chưa load xong

    // Icon item (padding bên trong)
    final pad = -2.0;
    _itemSprite!.render(
      canvas,
      position: Vector2(pad, pad),
      size: size - Vector2.all(pad * 2),
    );

    // 🧩 Badge mảnh ghép (nếu có)
    if (isFragment && _puzzleSprite != null) {
      final badgeSize = size.x * 0.35;
      final badgeX = size.x - badgeSize - 4;
      final badgeY = size.y - badgeSize - 4;

      // Nền vàng cam cho puzzle badge
      final badgeRect = Rect.fromLTWH(badgeX, badgeY, badgeSize, badgeSize);
      final badgeBg = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF3B0), Color(0xFFFFC107)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(badgeRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(badgeRect, const Radius.circular(6)),
        badgeBg,
      );

      // Render puzzle icon
      _puzzleSprite!.render(
        canvas,
        position: Vector2(badgeX + 2, badgeY + 2),
        size: Vector2(badgeSize - 4, badgeSize - 4),
      );

      // Vẽ text x/y nếu có dữ liệu mảnh
      if (fragmentOwned != null && fragmentMax != null) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${math.min(fragmentOwned!, fragmentMax!)}/${fragmentMax!}',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: badgeSize);

        tp.paint(
          canvas,
          Offset(badgeX + (badgeSize - tp.width) / 2, badgeY + badgeSize + 2),
        );
      }
    }
  }
}
