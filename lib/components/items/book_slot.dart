import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// Reuse your GetSkillBook mapping and Tuple2 here (or import if in another file).
class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  const Tuple2(this.item1, this.item2);
}

class GetSkillBook {
  static Map<String, Tuple2<int, int>> spriteMap() {
    final m = <String, Tuple2<int, int>>{
      'book_gray': Tuple2(1, 1),
      'scroll_brown': Tuple2(2, 1),
      'card_green': Tuple2(3, 1),
      'book_purple': Tuple2(4, 1),
      'book_gold': Tuple2(5, 1),
      'book_red': Tuple2(6, 1),
      'book_arrow': Tuple2(1, 2),
      'scroll_pink': Tuple2(2, 2),
      'card_green2': Tuple2(3, 2),
      'book_green': Tuple2(4, 2),
      'book_gold2': Tuple2(5, 2),
      'book_brown': Tuple2(6, 2),
      'book_ritual': Tuple2(1, 3),
      'scroll_vine': Tuple2(2, 3),
      'card_blue': Tuple2(3, 3),
      'book_blue': Tuple2(4, 3),
      'book_purple2': Tuple2(5, 3),
      'book_black': Tuple2(6, 3),
      'book_seal': Tuple2(1, 4),
      'scroll_fire': Tuple2(2, 4),
      'card_red': Tuple2(3, 4),
      'book_brown2': Tuple2(4, 4),
      'book_flame': Tuple2(5, 4),
      'book_water': Tuple2(6, 4),
      'book_metal': Tuple2(1, 5),
      'scroll_light': Tuple2(2, 5),
      'card_pink': Tuple2(3, 5),
      'book_purple3': Tuple2(4, 5),
      'book_nature': Tuple2(5, 5),
      'book_ice': Tuple2(6, 5),
    };

    for (var r = 1; r <= 5; r++) {
      for (var c = 1; c <= 6; c++) {
        m.putIfAbsent('item_${c}_$r', () => Tuple2(c, r));
      }
    }
    return m;
  }

  static Tuple2<int, int>? getCoords(String key) => spriteMap()[key];
  static bool isValidKey(String key) => spriteMap().containsKey(key);
}

/// ✅ SQUARE BookSlot component (renamed from CircularBookSlot)
class BookSlot extends PositionComponent with HasGameRef<FlameGame> {
  /// Spritesheet asset path
  final String spriteAsset;

  /// Key in GetSkillBook mapping, e.g. 'book_gray'
  String itemKey;

  /// Owned flag — if false will render dark overlay + optional lock
  bool owned;

  /// Size (width = height for square)
  final double slotSize;

  /// Whether show lock icon when not owned
  final bool showLock;

  /// Border thickness and color
  final double borderWidth;
  final Paint _borderPaint;

  /// Corner radius for rounded square (0 = sharp corners)
  final double cornerRadius;

  ui.Image? _sheetImage;
  Sprite? _itemSprite;
  Sprite? _lockSprite;

  // grid config
  final int cols;
  final int rows;

  BookSlot({
    required this.itemKey,
    this.spriteAsset = 'items/BiKip.png',
    this.owned = false,
    this.slotSize = 80, // ✅ Changed from radius to slotSize
    this.showLock = true,
    this.borderWidth = 3,
    this.cornerRadius = 8, // ✅ ADD rounded corners (0 = sharp)
    this.cols = 6,
    this.rows = 5,
    required int size,
    required int level,
  }) : _borderPaint = Paint()
         ..style = PaintingStyle.stroke
         ..strokeWidth = borderWidth
         ..color = Colors.brown.shade300;

  @override
  Future<void> onLoad() async {
    size = Vector2.all(slotSize); // ✅ Square size
    anchor = Anchor.center;

    // load spritesheet image
    try {
      _sheetImage = await gameRef.images.load(spriteAsset);
    } catch (e) {
      debugPrint('BookSlot: failed to load $spriteAsset -> $e');
    }

    // Try to load lock icon
    try {
      final uiLock = await gameRef.images.load('ui/lock.png');
      _lockSprite = Sprite(uiLock);
    } catch (_) {
      _lockSprite = null;
    }

    // set initial sprite
    await _updateSpriteForKey(itemKey);
  }

  /// Public API: set a new item key and refresh sprite
  Future<void> setKey(String key) async {
    itemKey = key;
    await _updateSpriteForKey(key);
  }

  Future<void> setOwned(bool v) async {
    owned = v;
  }

  Future<void> _updateSpriteForKey(String key) async {
    if (_sheetImage == null) return;
    final coords = GetSkillBook.getCoords(key);
    if (coords == null) {
      _itemSprite = _spriteFromGrid(_sheetImage!, 1, 1);
    } else {
      _itemSprite = _spriteFromGrid(_sheetImage!, coords.item1, coords.item2);
    }
  }

  Sprite _spriteFromGrid(ui.Image image, int gridX, int gridY) {
    final cellW = image.width / cols;
    final cellH = image.height / rows;
    final dx = (gridX - 1) * cellW;
    final dy = (gridY - 1) * cellH;

    final srcPos = Vector2(dx + 0.5, dy + 0.5);
    final srcSize = Vector2(cellW - 1, cellH - 1);
    return Sprite(image, srcPosition: srcPos, srcSize: srcSize);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final rect = Rect.fromLTWH(0, 0, slotSize, slotSize);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius));

    // 1) ✅ Draw background SQUARE with rounded corners
    final bgPaint = Paint()..color = Colors.grey.shade900;
    canvas.drawRRect(rrect, bgPaint);

    // 2) ✅ Draw item sprite (fit inside with padding)
    if (_itemSprite != null) {
      final pad = slotSize * 0.08; // 8% padding
      final spriteRect = Rect.fromLTWH(
        pad,
        pad,
        slotSize - pad * 2,
        slotSize - pad * 2,
      );

      _itemSprite!.renderRect(canvas, spriteRect);
    } else {
      // fallback: placeholder
      final placeholder = Paint()..color = Colors.grey.shade700;
      final placeholderRect = Rect.fromCenter(
        center: Offset(slotSize / 2, slotSize / 2),
        width: slotSize * 0.6,
        height: slotSize * 0.6,
      );
      canvas.drawRect(placeholderRect, placeholder);
    }

    // 3) ✅ If not owned → overlay semi-transparent black (SQUARE)
    if (!owned) {
      final overlay = Paint()..color = Colors.black.withOpacity(0.6);
      canvas.drawRRect(rrect, overlay);

      // optional: draw lock icon at top-right corner
      if (showLock && _lockSprite != null) {
        final lockSize = slotSize * 0.8;
        final lockDst = Rect.fromLTWH(
          slotSize - lockSize - 6,
          6,
          lockSize,
          lockSize,
        );
        _lockSprite!.renderRect(canvas, lockDst);
      } else if (showLock && _lockSprite == null) {
        // draw lock emoji fallback
        final textPainter = TextPainter(
          text: const TextSpan(text: '🔒', style: TextStyle(fontSize: 32)),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(slotSize - textPainter.width - 6, 6));
      }
    }

    // 4) ✅ Draw border SQUARE with rounded corners
    final borderRect = Rect.fromLTWH(
      borderWidth / 2,
      borderWidth / 2,
      slotSize - borderWidth,
      slotSize - borderWidth,
    );
    final borderRRect = RRect.fromRectAndRadius(
      borderRect,
      Radius.circular(cornerRadius),
    );
    canvas.drawRRect(borderRRect, _borderPaint);
  }

  @override
  bool containsPoint(Vector2 point) {
    // ✅ Rectangle hitbox (not circular)
    return point.x >= 0 &&
        point.x <= slotSize &&
        point.y >= 0 &&
        point.y <= slotSize;
  }
}
