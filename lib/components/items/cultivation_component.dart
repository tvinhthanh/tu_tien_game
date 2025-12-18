import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_equiment.dart'; // 👈 Import helper

/// Ô item vuông có nền bo góc + icon từ sprite sheet + (tuỳ chọn) badge mảnh ghép
/// ✅ Dùng GetEqui helper để load sprites
class ItemCultivationComponent extends PositionComponent with HasGameRef {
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

  ItemCultivationComponent({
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

  /// Load sprite của item theo key từ GetEqui helper
  Future<Sprite> _loadItemSprite(String key) async {
    // 👉 Dùng GetEqui.getCoords() từ helper
    final coords = GetEqui.getCoords(key);
    if (coords == null) {
      debugPrint('⚠️ Item not found: $key, using default');
      return _spriteFromGrid(1, 1);
    }
    // GetEqui trả về Tuple2, truy cập qua .item1, .item2
    return _spriteFromGrid(coords.item1, coords.item2);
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

  @override
  void render(Canvas canvas) {
    if (_itemSprite == null) return; // Chưa load xong

    // Icon item (padding âm để icon to hơn ô)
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
