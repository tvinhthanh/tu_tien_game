import 'package:flame/components.dart';
import 'package:flutter/material.dart';

const bgAsset = 'backgrounds/VetMuc.png';

class TitleWithBackground extends PositionComponent with HasGameRef {
  final String title;
  final Vector2 hostSize;
  final double fontSize;
  final Color textColor;

  double _opacity = 1.0;

  TitleWithBackground({
    required this.title,
    required this.hostSize,
    this.fontSize = 18,
    this.textColor = Colors.white,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final textPaint = TextPaint(
      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        shadows: const [
          Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2),
        ],
      ),
    );

    final double textWidth = fontSize * 8;
    final textHeight = fontSize * 2.5;

    final bg = SpriteComponent()
      ..sprite = await Sprite.load(bgAsset)
      ..size = Vector2(textWidth, textHeight)
      ..anchor = Anchor.topCenter
      ..position = Vector2(hostSize.x / 2, 0);

    final text = TextComponent(
      text: title,
      anchor: Anchor.center,
      position: bg.size / 2,
      textRenderer: textPaint,
    );

    bg.add(text);
    add(bg);
  }

  // ✅ Opacity property
  double get opacity => _opacity;

  set opacity(double value) {
    _opacity = value.clamp(0.0, 1.0);
  }

  // ✅ Apply opacity when rendering
  @override
  void renderTree(Canvas canvas) {
    if (_opacity <= 0.0) return;

    if (_opacity < 1.0) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(255, 255, 255, _opacity),
      );
      super.renderTree(canvas);
      canvas.restore();
    } else {
      super.renderTree(canvas);
    }
  }
}
