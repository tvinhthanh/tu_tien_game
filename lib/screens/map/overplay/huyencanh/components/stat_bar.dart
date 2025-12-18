import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class TopStatsHud extends PositionComponent with HasGameRef {
  final double atk;
  final double hp;
  final double linhCan;

  final double spacing;
  final Vector2? customPosition;

  TopStatsHud({
    required this.atk,
    required this.hp,
    required this.linhCan,
    this.spacing = 10,
    this.customPosition,
  }) {
    position = customPosition ?? Vector2(8, 8);
    anchor = Anchor.topLeft;
  }

  @override
  Future<void> onLoad() async {
    // 🧩 Tự động set sẵn các đường dẫn
    const bgAsset = 'backgrounds/VetMuc.png';
    const iconSheetAsset = 'items/IconMini.png';

    // 🔢 Tạo 3 dòng stat
    final rows = [
      StatRowComponent(
        iconKey: 'attack',
        valueText: atk.toStringAsFixed(0),
        bgAsset: bgAsset,
        iconSheetAsset: iconSheetAsset,
      ),
      StatRowComponent(
        iconKey: 'heart',
        valueText: hp.toStringAsFixed(0),
        bgAsset: bgAsset,
        iconSheetAsset: iconSheetAsset,
      ),
      StatRowComponent(
        iconKey: 'yinyang',
        valueText: linhCan.toStringAsFixed(0),
        bgAsset: bgAsset,
        iconSheetAsset: iconSheetAsset,
      ),
    ];

    double x = 0;
    for (final row in rows) {
      await add(row);
      await row.loaded; // chờ load sprite và text xong
      row.position = Vector2(x, 0);
      x += row.size.x + spacing;
    }

    size = Vector2(x - spacing, rows.first.size.y);
  }
}

/// =====================================
/// 🌟 Reuse component dòng (icon + value)
/// =====================================
class StatRowComponent extends PositionComponent with HasGameRef {
  final String iconKey;
  final String valueText;
  final String bgAsset;
  final String iconSheetAsset;

  final EdgeInsets padding;
  final double gap;
  final double iconSize;
  final double fontSize;

  SpriteComponent? _bg;
  SpriteComponent? _icon;
  TextComponent? _text;

  StatRowComponent({
    required this.iconKey,
    required this.valueText,
    required this.bgAsset,
    required this.iconSheetAsset,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    this.gap = 2,
    this.iconSize = 22,
    this.fontSize = 12,
    Vector2? position,
  }) {
    this.position = position ?? Vector2.zero();
    anchor = Anchor.topLeft;
  }

  @override
  Future<void> onLoad() async {
    final bgSprite = await Sprite.load(bgAsset);
    final sheet = await game.images.load(iconSheetAsset);

    final coords = GetMiniIcon.getCoords(iconKey) ?? const Tuple2(1, 1);
    final iconSprite = await spriteAtImageRect(
      sheet,
      gridX: coords.item1,
      gridY: coords.item2,
      tileWidth: 284,
      tileHeight: 300,
    );

    final textPaint = TextPaint(
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );

    final tp = textPaint.toTextPainter(valueText);
    final textWidth = tp.width;
    final textHeight = tp.height;

    final height = iconSize > textHeight ? iconSize : textHeight;
    size = Vector2(
      padding.left + iconSize + gap + textWidth + padding.right,
      padding.top + height + padding.bottom,
    );

    _bg = SpriteComponent(sprite: bgSprite, size: size);
    _icon = SpriteComponent(
      sprite: iconSprite,
      size: Vector2.all(iconSize),
      position: Vector2(padding.left, (size.y - iconSize) / 2),
    );
    _text = TextComponent(
      text: valueText,
      textRenderer: textPaint,
      position: Vector2(
        padding.left + iconSize + gap,
        (size.y - textHeight) / 2,
      ),
    );

    addAll([_bg!, _icon!, _text!]);
  }
}

/// ============================
/// 🧩 Helper icon mapping
/// ============================
class GetMiniIcon {
  static Map<String, Tuple2<int, int>> spriteMap() => {
    "attack": Tuple2(1, 1),
    "swords": Tuple2(2, 1),
    "heart": Tuple2(3, 1),
    "yinyang": Tuple2(4, 1),
    "clockflame": Tuple2(5, 1),
  };
  static Tuple2<int, int>? getCoords(String key) => spriteMap()[key];
}

class Tuple2<T1, T2> {
  final T1 item1;
  final T2 item2;
  const Tuple2(this.item1, this.item2);
}

Future<Sprite> spriteAtImageRect(
  ui.Image image, {
  required int gridX,
  required int gridY,
  required double tileWidth,
  required double tileHeight,
}) async {
  final srcX = (gridX - 1) * tileWidth;
  final srcY = (gridY - 1) * tileHeight;
  return Sprite(
    image,
    srcPosition: Vector2(srcX, srcY),
    srcSize: Vector2(tileWidth, tileHeight),
  );
}
