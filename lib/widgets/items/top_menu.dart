import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';
import 'package:tu_tien_game/components/items/get_item.dart';
import 'dart:ui' as ui;

class TopMenuComponent extends PositionComponent {
  final Function(String) onMenuTap;
  final double menuHeight;
  final double spacing;

  final List<_MenuItem> _menuItems = [];
  _ItemDisplay? _itemDisplay;

  TopMenuComponent({
    required this.onMenuTap,
    this.menuHeight = 58,
    this.spacing = 0,
  }) : super(anchor: Anchor.topCenter);

  @override
  Future<void> onLoad() async {
    // Bảng màu test (mỗi nút 1 màu khác nhau)
    final List<Color> debugColors = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.yellow,
      Colors.pink,
    ];

    final menuData = [
      {'itemKey': 'kydanh', 'label': 'Ký Danh'},
      {'itemKey': 'nhiemvu', 'label': 'Nhiệm Vụ'},
      {'itemKey': 'sukien', 'label': 'Sự Kiện'},
      {'itemKey': 'tienbang', 'label': 'Tiên Bảng'},
      {'itemKey': 'daolu', 'label': 'Đạo Lữ'},
      {'itemKey': 'sudo', 'label': 'Sư Đồ'},
      {'itemKey': 'thuongthanh', 'label': 'Thương Thành'},
      {'itemKey': 'giatoc', 'label': 'Gia Tộc'},
    ];

    double row1Y = 0;
    double row2Y = menuHeight + 8; // khoảng cách giữa 2 hàng

    for (int i = 0; i < menuData.length; i++) {
      final data = menuData[i];
      final itemKey = data['itemKey']!;
      final label = data['label']!;
      final color = (i < debugColors.length)
          ? debugColors[i]
          : Colors.grey; // ✅ luôn có màu hợp lệ

      final menuItem = _MenuItem(
        itemKey: itemKey,
        label: label,
        size: Vector2(menuHeight, menuHeight),
        color: color,
        onTap: () {
          debugPrint('👉 Tap on menu: $itemKey');

          if (itemKey == 'sukien' || itemKey == 'tienbang') {
            _itemDisplay?.showTile(
              itemKey == 'sukien' ? 0 : 1, // gridX tùy bạn
              0, // gridY
            );
          } else {
            _itemDisplay?.showItem(itemKey);
          }

          onMenuTap(itemKey);
        },
      );

      // Vị trí từng nút
      if (i >= 6) {
        if (i == 6) {
          menuItem.position = Vector2(0, row2Y);
        } else if (i == 7) {
          menuItem.position = Vector2(menuHeight * 5, row2Y);
        }
      } else {
        menuItem.position = Vector2(menuHeight * i, row1Y);
      }

      add(menuItem);
      _menuItems.add(menuItem);
    }

    _itemDisplay = _ItemDisplay(displaySize: 150)
      ..priority =
          -1 // Đưa ra sau để không che vùng tap
      ..position = Vector2(size.x / 2, menuHeight * 2 + 60);
    add(_itemDisplay!);

    size = Vector2(menuHeight * 6, menuHeight * 2 + 8);
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    _itemDisplay?.position = Vector2(size.x / 2, size.y + 90);
  }
}

// ============ ITEM DISPLAY ============
// class _ItemDisplay extends PositionComponent with HasGameRef {
//   final String spriteAsset = 'items/FullIcon.png';
//   final double tileSize = 512;
//   final double displaySize;

//   ui.Image? _image;
//   int _cols = 0;
//   int _rows = 0;

//   _ItemDisplay({this.displaySize = 100})
//     : super(size: Vector2.all(displaySize), anchor: Anchor.center);

//   @override
//   Future<void> onLoad() async {
//     try {
//       _image = await game.images.load(spriteAsset);
//       final info = sheetInfo(_image!, tile: tileSize);
//       _cols = info.cols;
//       _rows = info.rows;
//     } catch (e) {
//       debugPrint('Error loading item spritesheet: $e');
//     }
//   }

//   @override
//   void render(Canvas canvas) {
//     // Tô màu nhẹ cho biết vị trí display (debug)
//     final paint = Paint()..color = Colors.white.withOpacity(0.05);
//     canvas.drawRect(size.toRect(), paint);
//     super.render(canvas);
//   }
// }
class _ItemDisplay extends PositionComponent with HasGameRef {
  final String spriteAsset = 'items/FullIcon.png';
  final double tileSize = 512;
  final double displaySize;

  ui.Image? _image;
  int _cols = 0;
  int _rows = 0;

  // item hiện tại đang hiển thị
  Sprite? _currentSprite;

  _ItemDisplay({this.displaySize = 100})
    : super(size: Vector2.all(displaySize), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    try {
      _image = await game.images.load(spriteAsset);
      final info = sheetInfo(_image!, tile: tileSize);
      _cols = info.cols;
      _rows = info.rows;
    } catch (e) {
      debugPrint('Error loading item spritesheet: $e');
    }
  }

  // Hiển thị item theo itemKey
  void showItem(String itemKey) {
    final coords = GetItem.getCoords(itemKey);
    if (_image != null && coords != null) {
      _currentSprite = spriteAtImage(
        _image!,
        gridX: coords.item1,
        gridY: coords.item2,
        tile: tileSize,
      );
      debugPrint('Show item: $itemKey at (${coords.item1}, ${coords.item2})');
    }
  }

  // Hiển thị tile trực tiếp theo gridX/gridY
  void showTile(int gridX, int gridY) {
    if (_image != null) {
      _currentSprite = spriteAtImage(
        _image!,
        gridX: gridX,
        gridY: gridY,
        tile: tileSize,
      );
      debugPrint('Show tile at ($gridX, $gridY)');
    }
  }

  @override
  void render(Canvas canvas) {
    // Background nhẹ
    final paint = Paint()..color = Colors.white.withOpacity(0.05);
    canvas.drawRect(size.toRect(), paint);

    // Render sprite hiện tại
    _currentSprite?.render(
      canvas,
      size: size,
      position: Vector2(size.x / 2, size.y / 2),
      anchor: Anchor.center,
    );

    super.render(canvas);
  }
}

// ============ MENU ITEM ============
class _MenuItem extends PositionComponent with TapCallbacks, HasGameRef {
  final String itemKey;
  final String label;
  final Color color;
  final VoidCallback onTap;

  ui.Image? _sheetImage;
  ui.Image? _backgroundImage;
  Sprite? _sprite;
  Sprite? _backgroundSprite;
  bool _isPressed = false;

  static const String spriteAsset = 'items/FullIcon.png';
  static const String backgroundAsset = 'items/NenIcon.png';
  static const double tileSize = 512;

  _MenuItem({
    required this.itemKey,
    required this.label,
    required Vector2 size,
    required this.color,
    required this.onTap,
  }) : super(size: size, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    try {
      _sheetImage = await game.images.load(spriteAsset);
      _backgroundImage = await game.images.load(backgroundAsset);
      _backgroundSprite = Sprite(_backgroundImage!);

      final coords = GetItem.getCoords(itemKey);
      if (coords != null) {
        _sprite = spriteAtImage(
          _sheetImage!,
          gridX: coords.item1,
          gridY: coords.item2,
          tile: tileSize,
        );
      }
    } catch (e) {
      debugPrint('Error loading menu sprite for $itemKey: $e');
    }
  }

  @override
  void render(Canvas canvas) {
    // Màu debug (xem vùng tap)
    final paint = Paint()..color = color.withOpacity(0.3);
    canvas.drawRect(size.toRect(), paint);

    if (_backgroundSprite != null) {
      _backgroundSprite!.render(
        canvas,
        size: size * 0.92,
        position: Vector2(size.x / 2, size.y / 2 - 5),
        anchor: Anchor.center,
      );
    }

    if (_sprite != null) {
      _sprite!.render(
        canvas,
        size: size * 0.9,
        position: Vector2(size.x / 2, size.y / 2 - 5),
        anchor: Anchor.center,
      );
    }

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x);

    tp.paint(canvas, Offset((size.x - tp.width) / 2, size.y - tp.height - 4));

    if (_isPressed) {
      final borderPaint = Paint()
        ..color = Colors.yellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRect(size.toRect(), borderPaint);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    _isPressed = true;
    debugPrint('Tap down on $itemKey');
  }

  @override
  void onTapUp(TapUpEvent event) {
    _isPressed = false;
    debugPrint('Tap up on $itemKey');
    onTap();
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _isPressed = false;
  }
}
