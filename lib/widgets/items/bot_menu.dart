import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';
import 'package:tu_tien_game/components/items/get_item.dart';
import 'dart:ui' as ui;

class BotMenuComponent extends PositionComponent {
  final Function(String) onMenuTap;
  final double menuHeight;
  final double spacing;

  final List<_MenuItem> _menuItems = [];
  _ItemDisplay? _itemDisplay;

  BotMenuComponent({
    required this.onMenuTap,
    this.menuHeight = 58,
    this.spacing = 0,
  }) : super(anchor: Anchor.topCenter);

  @override
  Future<void> onLoad() async {
    // Item hiển thị lớn ở giữa
    _itemDisplay = _ItemDisplay(displaySize: 150);
    add(_itemDisplay!);

    // --- Hàng dưới (5 nút) ---
    final bottomMenuData = [
      {'itemKey': 'nhanvat', 'label': 'Nhân Vật'},
      {'itemKey': 'congphap', 'label': 'Công Pháp'},
      {'itemKey': 'canco', 'label': 'Căn Cơ'},
      {'itemKey': 'tuido', 'label': 'Túi Đồ'},
      {'itemKey': 'gioivat', 'label': 'Giới Vực'},
    ];
    final bottomY = 0.0;
    final bottomMenuItems = addBottomMenu(bottomMenuData, bottomY);

    // --- Hàng trên (2 nút, tự truyền x/y) ---
    final topMenuData = [
      {
        'itemKey': 'lichluyen',
        'label': 'Lịch Luyện',
        'x': 1.0,
        'y': -menuHeight - 10,
      },
      {
        'itemKey': 'dongphu',
        'label': 'Động Phủ',
        'x': bottomMenuItems.last.position.x,
        'y': -menuHeight - 10,
      },
    ];
    addTopMenu(topMenuData);
  }

  // Hàng dưới
  List<_MenuItem> addBottomMenu(
    List<Map<String, String>> data,
    double yOffset,
  ) {
    double currentX = 0;
    final List<_MenuItem> bottomItems = [];
    for (final d in data) {
      final menuItem = _MenuItem(
        itemKey: d['itemKey']!,
        label: d['label']!,
        size: Vector2(menuHeight, menuHeight),
        onTap: () {
          _itemDisplay?.showItem(d['itemKey']!);
          onMenuTap(d['itemKey']!);
        },
      );
      menuItem.position = Vector2(currentX, yOffset);
      add(menuItem);
      _menuItems.add(menuItem);
      bottomItems.add(menuItem);

      currentX += menuHeight + spacing;
    }

    size = Vector2(currentX - spacing, menuHeight * 2 + 20);
    return bottomItems;
  }

  // Hàng trên
  void addTopMenu(List<Map<String, dynamic>> data) {
    for (final d in data) {
      final menuItem = _MenuItem(
        itemKey: d['itemKey']!,
        label: d['label']!,
        size: Vector2(menuHeight, menuHeight),
        onTap: () {
          _itemDisplay?.showItem(d['itemKey']!);
          onMenuTap(d['itemKey']!);
        },
      );

      // Dùng x/y truyền từ map nếu có
      final x = d['x'] as double? ?? 0.0;
      final y = d['y'] as double? ?? -menuHeight - 10;
      menuItem.position = Vector2(x, y);

      add(menuItem);
      _menuItems.add(menuItem);
    }
  }

  void showItem(String itemName) => _itemDisplay?.showItem(itemName);
  void showTileAt(int x, int y) => _itemDisplay?.showTile(x, y);

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    _itemDisplay?.position = Vector2(size.x / 2, size.y + 80);
  }
}

// ================= ITEM DISPLAY =================
class _ItemDisplay extends PositionComponent with HasGameRef {
  final String spriteAsset = 'items/FullIcon.png';
  final double tileSize = 512;
  final double displaySize;

  SpriteComponent? _sprite;
  ui.Image? _image;
  int _cols = 0;
  int _rows = 0;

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

  void showTile(int x, int y) {
    if (_image == null) return;
    try {
      if (x < 1 || x > _cols || y < 1 || y > _rows) return;
      final sprite = spriteAtImage(_image!, gridX: x, gridY: y, tile: tileSize);
      _sprite?.sprite = sprite;
    } catch (e) {
      debugPrint('Error showTile($x,$y): $e');
    }
  }

  void showItem(String itemName) {
    final coords = GetItem.getCoords(itemName);
    if (coords != null) showTile(coords.item1, coords.item2);
  }
}

// ================= MENU ITEM =================
class _MenuItem extends PositionComponent with TapCallbacks, HasGameRef {
  final String itemKey;
  final String label;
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
    required this.onTap,
  }) : super(size: size);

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
    if (_backgroundSprite != null) {
      _backgroundSprite!.render(
        canvas,
        size: size,
        position: Vector2(size.x / 2, size.y / 2 - 5),
        anchor: Anchor.center,
      );
    }
    if (_sprite != null) {
      _sprite!.render(
        canvas,
        size: size,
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
  void onTapDown(TapDownEvent event) => _isPressed = true;
  @override
  void onTapUp(TapUpEvent event) {
    _isPressed = false;
    onTap();
  }

  @override
  void onTapCancel(TapCancelEvent event) => _isPressed = false;
}
