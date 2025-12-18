import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class CultivationCharacterComponent extends PositionComponent
    with TapCallbacks, HasGameRef {
  final int currentExp;
  final int maxExp;

  bool get canBreakthrough => currentExp >= maxExp;

  late SpriteAnimationComponent yellowCircle;
  late SpriteAnimationComponent lightningCircle;
  SpriteAnimationComponent? dotPhaButton;
  late SpriteAnimationComponent tamCanh;
  late SpriteAnimationComponent tamMa;

  CultivationCharacterComponent({
    required this.currentExp,
    required this.maxExp,
  });

  @override
  Future<void> onLoad() async {
    final w = gameRef.size.x;
    final h = gameRef.size.y;

    size = Vector2(w * 0.85, w * 1.2);
    position = Vector2(w / 2 - size.x / 2, h * 0.1);

    // 🌕 Vòng sáng
    yellowCircle = SpriteAnimationComponent(
      animation: await loadAnimation(
        'yellow_circle',
        frameCount: 30,
        stepTime: 0.03,
      ),
      size: Vector2(300, 300),
      position: Vector2(size.x / 2 - 150, size.y / 2 - 150),
    );
    add(yellowCircle);

    // ⚡ Vòng sét
    lightningCircle = SpriteAnimationComponent(
      animation: await loadAnimation(
        'lightning_circle',
        frameCount: 30,
        stepTime: 0.03,
      ),
      size: Vector2(200, 200),
      position: Vector2(size.x / 2 - 100, size.y / 2 - 100),
    );
    add(lightningCircle);

    // ⚡ Đột Phá
    if (canBreakthrough) {
      dotPhaButton = SpriteAnimationComponent(
        animation: await loadAnimation(
          'dot_pha',
          frameCount: 30,
          stepTime: 0.03,
        ),
        size: Vector2(w * 0.55, w * 0.55 * 0.9),
        position: Vector2(size.x / 2 - w * 0.275, size.y * 0.25),
      );
      add(dotPhaButton!);
    }

    // 💚 Tâm Cảnh
    tamCanh = SpriteAnimationComponent(
      animation: await loadAnimation(
        'tam_canh',
        frameCount: 30,
        stepTime: 0.03,
      ),
      size: Vector2(w * 0.23, w * 0.23),
      position: Vector2(w * 0.12, size.y * 0.4),
    );
    add(tamCanh);

    // ❤️‍🔥 Tâm Ma
    tamMa = SpriteAnimationComponent(
      animation: await loadAnimation('tam_ma', frameCount: 30, stepTime: 0.03),
      size: Vector2(w * 0.23, w * 0.23),
      position: Vector2(size.x - w * 0.35, size.y * 0.4),
    );
    add(tamMa);
  }

  @override
  void onTapDown(TapDownEvent event) {
    final pos = event.localPosition;

    if (dotPhaButton != null &&
        dotPhaButton!.toRect().contains(pos.toOffset())) {
      print('⚡ Đột Phá');
    } else if (tamCanh.toRect().contains(pos.toOffset())) {
      print('🧘‍♂️ Tâm Cảnh');
    } else if (tamMa.toRect().contains(pos.toOffset())) {
      print('🔥 Tâm Ma');
    }
  }

  // Hàm tiện ích load animation từ sprite sheet
  Future<SpriteAnimation> loadAnimation(
    String name, {
    required int frameCount,
    required double stepTime,
  }) async {
    final image = await gameRef.images.load(
      '$name.png',
    ); // mỗi animation là 1 spritesheet
    return SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: frameCount,
        stepTime: stepTime,
        textureSize: Vector2(image.width / frameCount, image.height.toDouble()),
      ),
    );
  }
}
