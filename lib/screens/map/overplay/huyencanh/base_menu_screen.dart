import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_game.dart';

abstract class BaseMenuScreen extends PositionComponent
    with HasGameRef<HuyenCanhGame>, DragCallbacks {
  final String screenTitle;
  final Color primaryColor;
  VoidCallback? onBackToHome;

  late final PositionComponent contentHost;
  late final Vector2 contentSize;

  double scrollOffset = 0;
  double contentHeight = 0;

  // ✅ Cache sprite
  static Sprite? _cachedBackSprite;

  BaseMenuScreen({
    required this.screenTitle,
    required this.primaryColor,
    this.onBackToHome,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Size sẽ được override lại bởi openMenuScreen, nhưng cần set để nút back tính được vị trí
    size = Vector2(gameRef.size.x, 500);
    position = Vector2.zero();
    anchor = Anchor.topLeft;

    // ✅ Load back icon một lần duy nhất
    if (_cachedBackSprite == null) {
      try {
        const spriteAsset = 'items/IconMini.png';
        const tileWidth = 284.0;
        const tileHeight = 300.0;

        final image = await gameRef.images.load(spriteAsset);
        final coords = GetMiniIcon.getCoords('back');

        if (coords != null) {
          _cachedBackSprite = await spriteAtImageRect(
            image,
            gridX: coords.item1,
            gridY: coords.item2,
            tileWidth: tileWidth,
            tileHeight: tileHeight,
          );
        }
      } catch (e) {
        debugPrint('❌ Error loading back icon: $e');
      }
    }

    // ✅ Nút back ở góc dưới trái
    add(
      _BackButtonCached(
          sprite: _cachedBackSprite,
          onTap: () {
            // 👇 Gọi callback để đóng menu và notify overlay
            gameRef.closeMenuScreen();
            if (onBackToHome != null) {
              onBackToHome!();
            }
          },
        )
        ..position = Vector2(14, size.y - 10)
        ..priority = 9999,
    );

    // Content host
    contentSize = Vector2(size.x, size.y);
    contentHost = PositionComponent()
      ..position = Vector2.zero()
      ..size = contentSize
      ..anchor = Anchor.topLeft;
    add(contentHost);

    await buildContent(contentHost, contentSize);
    _calculateContentHeight();
  }

  void _calculateContentHeight() {
    double maxY = 0;
    for (final child in contentHost.children) {
      if (child is PositionComponent) {
        final childBottom = child.position.y + child.size.y;
        if (childBottom > maxY) {
          maxY = childBottom;
        }
      }
    }
    contentHeight = maxY;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (contentHeight <= size.y) return;

    scrollOffset -= event.localDelta.y;
    final maxScroll = contentHeight - size.y;
    scrollOffset = scrollOffset.clamp(0.0, maxScroll);
    contentHost.position.y = -scrollOffset;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.x, size.y));
    super.render(canvas);
    canvas.restore();
  }

  Future<void> buildContent(PositionComponent host, Vector2 hostSize);

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    size = Vector2(canvasSize.x, 700);
    contentHost.size = size.clone();
  }
}

// ✅ Back button đơn giản với sprite đã load sẵn
class _BackButtonCached extends PositionComponent with TapCallbacks {
  final VoidCallback onTap;
  final Sprite? sprite;

  _BackButtonCached({required this.onTap, this.sprite}) {
    size = Vector2(48, 48);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    if (sprite != null) {
      add(
        SpriteComponent(
          sprite: sprite,
          size: Vector2(56, 56),
          anchor: Anchor.center,
          position: Vector2(size.x / 2, size.y / 2),
        ),
      );
    }
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final radius = size.x / 2;
    final center = Offset(cx, cy);

    final bg = Paint()..color = Colors.black.withOpacity(0.6);
    canvas.drawCircle(center, radius, bg);

    final bd = Paint()
      ..color = Colors.cyan.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, bd);
  }

  @override
  void onTapDown(TapDownEvent event) => onTap();
}
