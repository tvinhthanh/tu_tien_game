import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

class RoundedButtonComponent extends PositionComponent with TapCallbacks {
  final String text;
  final VoidCallback? onPressed;
  final Color startColor;
  final Color endColor;
  final double borderRadius;
  final TextStyle textStyle;
  final double pressScale;

  RoundedButtonComponent({
    required Vector2 position,
    required Vector2 size,
    required this.text,
    this.onPressed,
    this.startColor = const Color(0xFFFFD54F),
    this.endColor = const Color(0xFFFF9800),
    this.borderRadius = 25.0,
    this.textStyle = const TextStyle(
      fontFamily: 'ThuPhapGiaoLong',
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.w400,
      shadows: [
        Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 3),
      ],
      decoration: TextDecoration.none,
    ),
    this.pressScale = 0.96,
    Anchor anchor = Anchor.topLeft,
  }) : super(position: position, size: size, anchor: anchor);

  // Hiệu ứng nhấn: co nhẹ khi down, trả về khi up/cancel
  void _shrink() {
    add(
      ScaleEffect.to(Vector2.all(pressScale), EffectController(duration: 0.06)),
    );
  }

  void _restore() {
    add(ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.06)));
  }

  @override
  void onTapDown(TapDownEvent event) {
    _shrink();
  }

  @override
  void onTapUp(TapUpEvent event) {
    _restore();
    onPressed?.call();
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _restore();
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Bóng mờ
    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.shift(const Offset(0, 3)), shadowPaint);

    // Nền gradient
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRRect(rrect, gradientPaint);

    // Viền sáng
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, borderPaint);

    // Text ở giữa
    final tp = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x);

    final textOffset = Offset(
      (size.x - tp.width) / 2,
      (size.y - tp.height) / 2,
    );
    tp.paint(canvas, textOffset);
  }

  // Quan trọng cho hit-test trong Flame 2.x (dựa trên kích thước component)
  @override
  bool containsLocalPoint(Vector2 point) {
    return point.x >= 0 &&
        point.y >= 0 &&
        point.x <= size.x &&
        point.y <= size.y;
  }
}
