import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'dart:ui' as ui;

class HeaderSettingComponent extends PositionComponent with HasGameRef {
  final Sprite spriteBg;
  final double screenWidth;

  HeaderSettingComponent({required this.spriteBg, required this.screenWidth});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Ảnh nền của header
    final bg = SpriteComponent(
      sprite: spriteBg,
      size: Vector2(screenWidth, 100),
      anchor: Anchor.bottomCenter,
      position: Vector2(screenWidth / 2, 0),
    );
    add(bg);

    try {
      // Sử dụng đúng path như trong GetMiniIconGame
      final image = await gameRef.images.load(
        'items/IconMini.png',
      ); // <- Sửa đây
      debugPrint('✅ Image loaded: ${image.width}x${image.height}');

      // Icon trái: settings
      final settingsSprite = _createIconSprite(image, "settings");
      if (settingsSprite != null) {
        final leftIcon = SpriteComponent(
          sprite: settingsSprite,
          size: Vector2(40, 40),
          position: Vector2(45, -60),
          anchor: Anchor.center,
        );
        add(leftIcon);
        debugPrint('✅ Settings icon added');
      }

      // Icon phải: in&out
      final backSprite = _createIconSprite(image, "in&out");
      if (backSprite != null) {
        final rightIcon = SpriteComponent(
          sprite: backSprite,
          size: Vector2(40, 40),
          position: Vector2(screenWidth - 45, -60),
          anchor: Anchor.center,
        );
        add(rightIcon);
        debugPrint('✅ Back icon added');
      }
    } catch (e) {
      debugPrint('❌ Error loading icons: $e');
      // Fallback với circles
      _addFallbackIcon(Vector2(45, -60), Colors.amber);
      _addFallbackIcon(Vector2(screenWidth - 45, -60), Colors.cyan);
    }

    // Text ở giữa
    final title = TextComponent(
      text: 'Kỷ nguyên tu luyện 36',
      anchor: Anchor.center,
      position: Vector2(screenWidth / 2, -60),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFF5D48E),
          fontSize: 20,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(color: Colors.black45, offset: Offset(1, 1), blurRadius: 2),
          ],
        ),
      ),
    );
    add(title);
  }

  Sprite? _createIconSprite(ui.Image image, String iconKey) {
    final coords = GetMiniIcon.getCoords(iconKey);
    if (coords == null) {
      debugPrint('Icon not found: $iconKey');
      return null;
    }

    const tileWidth = 284.0; // 1420 / 5
    const tileHeight = 300.0; // 900 / 3

    final srcX = (coords.item1 - 1) * tileWidth;
    final srcY = (coords.item2 - 1) * tileHeight;

    return Sprite(
      image,
      srcPosition: Vector2(srcX, srcY),
      srcSize: Vector2(tileWidth, tileHeight),
    );
  }

  void _addFallbackIcon(Vector2 position, Color color) {
    final fallbackIcon = CircleComponent(
      radius: 20,
      position: position,
      paint: Paint()..color = color.withOpacity(0.7),
      anchor: Anchor.center,
    );
    add(fallbackIcon);
  }
}
