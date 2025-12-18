import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/widgets/common/infor_box.dart';

class LinhDienGame extends FlameGame with TapCallbacks {
  late PlayerHeaderBox playerHeader;
  SpriteComponent? background;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await ready();

    // === 🌄 Background ===
    final bgSprite = await loadSprite('backgrounds/LinhDien.png');
    background = SpriteComponent(
      sprite: bgSprite,
      size: size,
      position: Vector2.zero(),
      priority: -1,
    );
    add(background!);

    // === 👤 Header bên trái ===
    playerHeader = PlayerHeaderBox()..position = Vector2(10, 30);
    add(playerHeader);

    // === 🟫 9 ô đất xếp dạng isometric ===
    _addSoilGrid();

    debugPrint('✅ LinhDienGame loaded successfully.');
  }

  void _addSoilGrid() {
    const double tileW = 120; // chiều rộng ô
    const double tileH = 60; // chiều cao ô
    const double offsetX = 60;
    const double offsetY = 30;

    // điểm bắt đầu giữa màn
    final double startX = size.x / 2 + 70;
    final double startY = size.y / 2 + 40;

    int index = 1;
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        // vị trí isometric
        final double isoX = startX + (col - row) * offsetX;
        final double isoY = startY + (col + row) * offsetY;

        final soil = _SoilTile(
          Vector2(isoX, isoY),
          Vector2(tileW, tileH),
          index,
        );
        add(soil);
        index++;
      }
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    background?.size = canvasSize;
  }
}

// =====================================================================
//                           Ô ĐẤT ISOMETRIC
// =====================================================================
class _SoilTile extends PositionComponent with TapCallbacks {
  final int index;
  bool _isPressed = false;

  _SoilTile(Vector2 position, Vector2 size, this.index)
    : super(position: position, size: size, anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Vẽ nền nâu
    final basePaint = Paint()
      ..color = const Color(0xFF8B4513).withOpacity(0.9)
      ..style = PaintingStyle.fill;

    // Vẽ viền khung
    final borderPaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Vẽ hình bình hành isometric (nghiêng trục X)
    final path = Path();
    final halfW = size.x / 2;
    final halfH = size.y / 2;

    path.moveTo(0, -halfH); // top
    path.lineTo(halfW, 0); // right
    path.lineTo(0, halfH); // bottom
    path.lineTo(-halfW, 0); // left
    path.close();

    // Nền
    canvas.drawPath(path, basePaint);

    // Viền
    canvas.drawPath(path, borderPaint);

    // Hiệu ứng khi bấm
    if (_isPressed) {
      canvas.drawPath(path, Paint()..color = Colors.black.withOpacity(0.25));
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    _isPressed = true;
    debugPrint('🪴 Bấm vào ô đất $index');
  }

  @override
  void onTapUp(TapUpEvent event) {
    _isPressed = false;
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _isPressed = false;
  }
}
