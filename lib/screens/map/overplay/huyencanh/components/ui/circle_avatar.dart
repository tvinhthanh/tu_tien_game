import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CircleAvatarComponent extends PositionComponent {
  final String imagePath;
  final double radius;
  final Gradient? backgroundGradient;

  late Sprite sprite;

  CircleAvatarComponent({
    required this.imagePath,
    required this.radius,
    this.backgroundGradient,
  });

  @override
  Future<void> onLoad() async {
    sprite = await _loadSprite(imagePath);
    size = Vector2.all(radius * 2);
  }

  /// 🔹 Load hình từ asset hoặc từ Internet
  Future<Sprite> _loadSprite(String path) async {
    try {
      if (path.startsWith('http')) {
        final data = await NetworkAssetBundle(Uri.parse(path)).load(path);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        return Sprite(frame.image);
      } else {
        // Local asset (ví dụ: assets/images/avatar.png)
        return await Sprite.load(path);
      }
    } catch (e) {
      debugPrint('⚠️ Lỗi load avatar "$path": $e');
      // fallback hình mặc định
      return await Sprite.load('assets/images/default_avatar.png');
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(radius, radius);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // === 🌊 Nền cyan ===
    final bgPaint = Paint()
      ..shader =
          (backgroundGradient ??
                  const LinearGradient(
                    colors: [
                      Color(0xFF00E5FF), // cyan sáng
                      Color(0xFF0BCDF5), // xanh ngọc đậm
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ))
              .createShader(rect);
    canvas.drawCircle(center, radius, bgPaint);

    // === 🌀 Clip tròn ===
    canvas.save();
    final clipPath = Path()..addOval(rect);
    canvas.clipPath(clipPath);

    // === 🧙‍♂️ Hình nhân vật ===
    sprite.renderRect(canvas, rect);
    canvas.restore();

    // === 💜 Viền tím gradient ===
    final borderGradient = const SweepGradient(
      colors: [
        Color(0xFFB388FF), // tím sáng
        Color(0xFF7C4DFF), // tím đậm
        Color(0xFFB388FF),
      ],
      startAngle: 0,
      endAngle: 6.28318, // 2π
    );

    final borderPaint = Paint()
      ..shader = borderGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(center, radius - 2, borderPaint);

    // === ✨ Viền sáng ngoài mờ nhẹ ===
    final glowPaint = Paint()
      ..color = const Color(0xFFB388FF).withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
    canvas.drawCircle(center, radius, glowPaint);
  }
}
