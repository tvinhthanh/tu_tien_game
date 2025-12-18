import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

// Ô item tròn: nền + viền + sprite mask tròn + overlay khóa (tuỳ chọn)
class CircularItemSlot extends PositionComponent with HasGameRef<FlameGame> {
  final String itemKey;
  final double radius; // bán kính hình tròn (=> đường kính = itemSize)
  final bool locked;

  ui.Image? _sheet;
  Sprite? _sprite;

  static const _cols = 4;
  static const _rows = 12;
  static const _sheetPath = 'items/FullItem.png';

  CircularItemSlot({
    required this.itemKey,
    required this.radius,
    this.locked = false,
    Vector2? position,
    Anchor anchor = Anchor.topLeft,
  }) : super(
         position: position ?? Vector2.zero(),
         size: Vector2.all(radius * 2),
         anchor: anchor,
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _sheet ??= await gameRef.images.load(_sheetPath);

    // nếu bạn có GetEqui.getCoords(key) thì dùng nó, ở đây minh hoạ tạm:
    final coords = _getCoords(itemKey);
    _sprite = _spriteFromGrid(_sheet!, coords.$1, coords.$2);
  }

  Sprite _spriteFromGrid(ui.Image image, int gridX, int gridY) {
    final cellW = image.width / _cols;
    final cellH = image.height / _rows;
    final dx = (gridX - 1) * cellW;
    final dy = (gridY - 1) * cellH;

    return Sprite(
      image,
      srcPosition: Vector2(dx + 1, dy + 1), // ăn bớt 1px chống bleed
      srcSize: Vector2(cellW - 2, cellH - 2),
    );
  }

  (int, int) _getCoords(String key) {
    // thay bằng GetEqui.getCoords(key) nếu có
    const map = {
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
    return map[key] ?? (1, 1);
  }

  @override
  void render(Canvas canvas) {
    final r = radius;
    final rect = size.toRect();
    final center = rect.center;

    // nền
    final bg = Paint()..color = const Color(0xFF2D3748);
    canvas.drawCircle(center, r, bg);

    // viền
    final border = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, r, border);

    // sprite mask tròn
    if (_sprite != null) {
      final pad = r * 0.12; // đệm bên trong
      final inner = Vector2((r - pad) * 2, (r - pad) * 2);
      final topLeft = Offset(center.dx - inner.x / 2, center.dy - inner.y / 2);

      canvas.save();
      final clip = Path()
        ..addOval(Rect.fromCircle(center: center, radius: r - 1));
      canvas.clipPath(clip);

      _sprite!.render(
        canvas,
        position: Vector2(topLeft.dx, topLeft.dy),
        size: inner,
        overridePaint: (Paint()..filterQuality = FilterQuality.medium),
      );

      canvas.restore();
    }

    // overlay khoá
    if (locked) {
      final dim = Paint()..color = Colors.black.withOpacity(0.55);
      canvas.drawCircle(center, r, dim);

      final tp = TextPainter(
        text: const TextSpan(text: '🔒', style: TextStyle(fontSize: 26)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
      );
    }
  }
}
