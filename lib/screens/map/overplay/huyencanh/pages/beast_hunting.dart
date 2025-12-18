// ===================== DIỆT YÊU =====================
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/components/items/item_component.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/rounder_button.dart';
import 'package:flame/events.dart';

class DietThuScreen extends BaseMenuScreen {
  DietThuScreen({VoidCallback? onBack})
    : super(
        screenTitle: 'Diệt Yêu',
        primaryColor: Colors.red,
        onBackToHome: onBack,
      );

  @override
  Future<void> buildContent(PositionComponent host, Vector2 hostSize) async {
    // Title
    add(
      TitleWithBackground(title: 'Diệt yêu', hostSize: size)
        ..anchor = Anchor.center
        ..position = Vector2(size.x / 2 - 200, -40),
    );

    // Container chính (nền trắng mờ)
    // Load background image
    final contentBgImage = await gameRef.images.load(
      'backgrounds/background-beasthunting.png',
    );
    final contentContainer = SpriteComponent(
      sprite: Sprite(contentBgImage),
      position: Vector2(hostSize.x * 0.05, 20),
      size: Vector2(hostSize.x * 0.9, hostSize.y * 0.3),
    )..anchor = Anchor.topLeft;

    // await host.add(contentContainer);

    await host.add(contentContainer);

    // ===== RƯƠNG PHẦN THƯỞNG (BÊN TRÁI) =====
    final chestSize = hostSize.y * 0.25;

    // 🎨 Nền dưới chest
    final chestBgImage = await gameRef.images.load(
      'backgrounds/background-chest.png',
    );
    contentContainer.add(
      SpriteComponent(
        sprite: Sprite(chestBgImage),
        size: Vector2(chestSize * 1.2, chestSize * 1.2),
        anchor: Anchor.center,
        position: Vector2(chestSize / 2 + 20, contentContainer.size.y / 2),
      ),
    );

    // Load chest image
    final chestImage = await gameRef.images.load('items/chest.png');
    contentContainer.add(
      SpriteComponent(
        sprite: Sprite(chestImage),
        size: Vector2(chestSize * 0.8, chestSize * 0.8),
        anchor: Anchor.center,
        position: Vector2(chestSize / 2 + 20, contentContainer.size.y / 2),
      ),
    );

    // ===== GRID ITEMS (BÊN PHẢI - 3x2) =====
    final gridStartX = chestSize + 30;
    final gridWidth = contentContainer.size.x - gridStartX - 20;
    final itemSize = gridWidth / 3.1; // 3 cột với khoảng cách
    final gridStartY = 20.0;

    final items = [
      {'key': 'robe_brown', 'isFragment': false},
      {'key': 'sword_green', 'isFragment': false},
      {'key': 'orb_fire', 'isFragment': false},
      {'key': 'circle_gold', 'isFragment': true, 'owned': 2, 'max': 5},
      {'key': 'lotus_green', 'isFragment': true, 'owned': 3, 'max': 5},
      {'key': 'boots_gold', 'isFragment': true, 'owned': 5, 'max': 5},
    ];

    // for (int i = 0; i < items.length; i++) {
    //   final row = i ~/ 3;
    //   final col = i % 3;
    //   final x = gridStartX + col * (itemSize + 10);
    //   final y = gridStartY + row * (itemSize + 10);
    // Icon item
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final row = i ~/ 3;
      final col = i % 3;
      final x = gridStartX + col * (itemSize + 10);
      final y = gridStartY + row * (itemSize + 10);

      // ✅ Chỉ cần truyền key - component tự lo việc load sprite!
      final tile = ItemTileComponent(
        itemKey: item['key'] as String, // 👈 Chỉ cần key
        position: Vector2(x, y),
        size: Vector2(itemSize, itemSize),
        isFragment: item['isFragment'] as bool,
        fragmentOwned: item['owned'] as int?,
        fragmentMax: item['max'] as int?,
        anchor: Anchor.topLeft,
      );

      await contentContainer.add(tile); // Dùng await vì có onLoad
      // }
    }

    // ===== MÔ TẢ TEXT =====
    final descriptionY = contentContainer.size.y + 40;

    // 🎨 Nền cho phần text + linh thú + button (đặt trước text để ở dưới)
    final sectionBgWidth = hostSize.x * 0.9;
    final sectionBgHeight = hostSize.y * 0.45;
    final sectionBgImage = await gameRef.images.load('backgrounds/LinhThu.png');
    host.add(
      SpriteComponent(
        sprite: Sprite(sectionBgImage),
        size: Vector2(sectionBgWidth, sectionBgHeight),
        anchor: Anchor.topCenter,
        position: Vector2(
          hostSize.x / 2,
          descriptionY - 10,
        ), // Bắt đầu từ trên text
      ),
    );

    // ===== HÌNH ẢNH LINH THÚ (đặt sau nền, trước text) =====
    final beastsY = descriptionY + 110;
    final beastsImageWidth = hostSize.x * 0.85;
    final beastsImageHeight = hostSize.y * 0.25;

    final beastsImage = await gameRef.images.load('backgrounds/LinhThu.png');
    host.add(
      SpriteComponent(
        sprite: Sprite(beastsImage),
        size: Vector2(beastsImageWidth, beastsImageHeight),
        anchor: Anchor.center,
        position: Vector2(hostSize.x / 2, beastsY),
      ),
    );

    host.add(
      TextComponent(
        text: 'Người triệu hồi có thể chọn người chơi lập đội, và sử',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descriptionY),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: 'dụng ',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descriptionY + 18),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: '[chuông linh thú]',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08 + 38, descriptionY + 18),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFFFF6B35),
            fontSize: 13,
            fontWeight: FontWeight.bold,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: ' để triệu hồi yêu quái, nếu',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08 + 148, descriptionY + 18),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: 'trong thời gian quy định đánh bại yêu quái thì sẽ',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descriptionY + 36),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: 'được chia phần thưởng theo mức sát thương gây ra',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descriptionY + 54),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    host.add(
      TextComponent(
        text: 'của từng người chơi.',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descriptionY + 72),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );

    // ===== HÌNH ẢNH LINH THÚ (1 tấm hình) =====
    // final beastsY = descriptionY + 110;
    // final beastsImageWidth = hostSize.x * 0.85;
    // final beastsImageHeight = hostSize.y * 0.25;

    // 🎨 Nền dưới phần linh thú
    // final beastBgImage = await gameRef.images.load(
    //   'backgrounds/beast_section_bg.png',
    // );
    // host.add(
    //   SpriteComponent(
    //     sprite: Sprite(beastBgImage),
    //     size: Vector2(hostSize.x * 0.9, hostSize.y * 0.35),
    //     anchor: Anchor.center,
    //     position: Vector2(hostSize.x / 2, beastsY + 40),
    //   ),
    // );

    // final beastsImage = await gameRef.images.load('backgrounds/LinhThu.png');
    // host.add(
    //   SpriteComponent(
    //     sprite: Sprite(beastsImage),
    //     size: Vector2(beastsImageWidth, beastsImageHeight),
    //     anchor: Anchor.center,
    //     position: Vector2(hostSize.x / 2, beastsY),
    //   ),
    // );

    // ===== BUTTON TRIỆU HỘI YÊU QUÁI =====
    final buttonY = beastsY + 130;
    host.add(
      RoundedButtonComponent(
        position: Vector2(hostSize.x / 2 - 100, buttonY),
        size: Vector2(200, 45),
        startColor: const Color(0xFFFFB300),
        endColor: const Color(0xFFFF8F00),
        text: 'Triệu Hội Yêu Quái',
        onPressed: _onSummonBeast,
      ),
    );

    // ===== HIỆN ĐANG SỞ HỮU =====
    final ownershipY = buttonY + 65;

    // Load icon bell
    final iconImage = await gameRef.images.load('items/IconMini.png');
    final bellCoords = GetMiniIcon.getCoords('bell');

    // Text "Hiện đang sở hữu"
    host.add(
      TextComponent(
        text: 'Hiện đang sở hữu ',
        anchor: Anchor.centerRight,
        position: Vector2(hostSize.x / 2 + 25, ownershipY),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );

    // Icon bell ở giữa
    if (bellCoords != null) {
      final bellSprite = await spriteAtImageRect(
        iconImage,
        gridX: bellCoords.item1,
        gridY: bellCoords.item2,
        tileWidth: 284, // 1420 / 5
        tileHeight: 300, // 900 / 3
      );

      host.add(
        SpriteComponent(
          sprite: bellSprite,
          size: Vector2(18, 18),
          anchor: Anchor.center,
          position: Vector2(hostSize.x / 2 + 40, ownershipY),
        ),
      );
    }

    // Số "0"
    host.add(
      TextComponent(
        text: ' 0',
        anchor: Anchor.centerLeft,
        position: Vector2(hostSize.x / 2 + 50, ownershipY),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _onSummonBeast() {
    print('Triệu hồi yêu quái');
    // TODO: Show summoning dialog or start battle
  }
}
