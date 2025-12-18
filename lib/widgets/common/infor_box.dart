import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PlayerHeaderBox extends PositionComponent {
  late SpriteComponent background;
  late SpriteComponent avatar;
  late TextComponent nameText;
  late TextComponent levelText;

  // Box tiền tệ chung
  late SpriteComponent coinBackground;
  late PositionComponent coinBlock;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    size = Vector2(440, 80); // tổng chiều ngang
    anchor = Anchor.topLeft;

    // === Load avatar từ internet ===
    final url = 'https://i.pravatar.cc/150';
    final response = await http.get(Uri.parse(url));
    final bytes = response.bodyBytes;

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final avatarSprite = Sprite(image);

    // === Avatar tròn ===
    avatar = SpriteComponent(
      sprite: avatarSprite,
      size: Vector2(50, 50),
      anchor: Anchor.center,
      position: Vector2(37, size.y / 2),
    );

    // Viền tròn avatar
    final border = CircleComponent(
      radius: 25,
      anchor: Anchor.center,
      position: avatar.position,
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    add(border);
    add(avatar);

    // === Background chính ===
    final bgSprite = await Sprite.load('ui/KhungAvatar.png');
    background = SpriteComponent(
      sprite: bgSprite,
      size: Vector2(220, 80),
      anchor: Anchor.topLeft,
      position: Vector2.zero(),
    );
    add(background);

    // === Name + Level ===
    nameText = TextComponent(
      text: 'Thiên Vận Tử',
      anchor: Anchor.topLeft,
      position: Vector2(80, 14),
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24,
          fontFamily: 'ThuPhapGiaoLong',
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(nameText);

    levelText = TextComponent(
      text: 'Luyện Khí Kỳ • Tầng 9',
      anchor: Anchor.topLeft,
      position: Vector2(80, 44),
      textRenderer: TextPaint(
        style: const TextStyle(fontSize: 14, color: Colors.black),
      ),
    );
    add(levelText);

    // === Box tiền tệ chung ngang với background ===
    final coinSprite = await Sprite.load('ui/KhungAvatar2.png');
    coinBackground = SpriteComponent(
      sprite: coinSprite,
      size: Vector2(180, 70),
      anchor: Anchor.topLeft,
      position: Vector2(180, 0),
    );
    add(coinBackground);

    // === Block tiền tệ chung ===
    coinBlock = PositionComponent(
      size: Vector2(140, 60),
      position: Vector2(240, 10),
    );

    // Dữ liệu hiển thị
    final stats = [
      {'label': 'Gold: 1000', 'color': Colors.yellow},
      {'label': 'Gem: 50', 'color': Colors.blueAccent},
      {'label': 'Energy: 200', 'color': Colors.green},
    ];

    double yOffset = 0; // để căn dòng

    for (final stat in stats) {
      // Tạo TextComponent
      final text = TextComponent(
        text: stat['label'] as String,
        anchor: Anchor.topLeft,
        position: Vector2(5, 5), // padding bên trong
        textRenderer: TextPaint(
          style: TextStyle(
            fontSize: 8,
            color: stat['color'] as Color,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      // Tính kích thước box dựa trên text
      final boxWidth = 100.0;
      final boxHeight = text.height + 10;

      // Tạo border riêng cho từng dòng
      final borderBox = RectangleComponent(
        size: Vector2(boxWidth, boxHeight),
        paint: Paint()
          ..color = Colors.black
              .withOpacity(0.3) // nền mờ nhẹ
          ..style = PaintingStyle.fill,
      );

      final borderStroke = RectangleComponent(
        size: Vector2(boxWidth, boxHeight),
        paint: Paint()
          ..color = Colors.white.withOpacity(0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Gom border + text lại
      final container =
          PositionComponent(
              position: Vector2(0, yOffset),
              size: Vector2(boxWidth, boxHeight),
            )
            ..add(borderBox)
            ..add(borderStroke)
            ..add(text);

      coinBlock.add(container);

      yOffset += boxHeight;
    }

    add(coinBlock);
  }
}
