import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_home.dart';

class HuyenCanhGame extends FlameGame {
  // giữ nguyên backgroundMain/backgroundCloud/cloudMask ...
  final PositionComponent contentHost;
  Function(bool hasActiveMenu)? onMenuStateChanged;

  BaseMenuScreen? currentMenuScreen;

  // // Gọi hàm này khi mở menu con
  // void openMenuScreen(BaseMenuScreen menuScreen) {
  //   if (currentMenuScreen != null) {
  //     remove(currentMenuScreen!);
  //   }

  //   currentMenuScreen = menuScreen;
  //   add(menuScreen);

  //   // 👂 Notify overlay: có menu đang mở (ẩn nút back overlay)
  //   onMenuStateChanged?.call(true);
  // }
  // Trước:
  // BaseMenuScreen nhấn back → closeMenuScreen() → callback → showInHost()
  //                           ❌ Conflict: remove 2 lần
  // Sau:
  // BaseMenuScreen nhấn back → callback → showInHost() + notify(false)
  //                           ✅ Chỉ remove 1 lần, clean!
  Future<void> openMenuScreen(BaseMenuScreen menuScreen) async {
    // ✅ Xóa tất cả children trong contentHost (bao gồm menu cũ nếu có)
    contentHost.children.toList().forEach((child) => child.removeFromParent());

    currentMenuScreen = menuScreen;

    // ✅ Add vào contentHost (giống showInHost) thay vì add vào game root
    menuScreen
      ..position = Vector2.zero()
      ..size = contentHost.size
      ..anchor = Anchor.topLeft
      ..priority = 0;

    await contentHost.add(menuScreen);

    // 👂 Notify overlay: có menu đang mở (ẩn nút back overlay)
    onMenuStateChanged?.call(true);
  }

  // Gọi hàm này khi đóng menu con
  void closeMenuScreen() {
    if (currentMenuScreen != null) {
      // ✅ Xóa tất cả children trong contentHost
      contentHost.children.toList().forEach(
        (child) => child.removeFromParent(),
      );
      currentMenuScreen = null;

      // 👂 Notify overlay: không còn menu (hiện nút back overlay)
      onMenuStateChanged?.call(false);
    }
  }

  HuyenCanhGame()
    : contentHost = PositionComponent()
        ..position = Vector2.zero()
        ..size = Vector2.zero()
        ..anchor = Anchor.topLeft
        ..priority = 0;

  SpriteComponent? backgroundMain;
  SpriteComponent? backgroundCloud;
  RectangleComponent? cloudMask;
  PositionComponent? activeScreen;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadBaseBackground();
    // thêm host để nhét nội dung bên trong (thay vì add trực tiếp vào scene)
    add(contentHost);

    // mở HomeScreen (header ở scene), còn phần HomeComponent sẽ nhét vào host
    await add(HomeScreen());
  }

  Future<void> _loadBaseBackground() async {
    // Layer 1: Huyencanh (full + phủ đen 75%)
    final bgMain = await loadSprite('backgrounds/huyencanh.png');
    backgroundMain = SpriteComponent(
      sprite: bgMain,
      size: size,
      paint: Paint()..color = Colors.black.withOpacity(0.75),
      priority: -20,
    )..position = Vector2.zero();
    add(backgroundMain!);

    // Layer 2: BGLinhDien (80% chiều cao)
    final bgCloud = await loadSprite('backgrounds/BGLinhDien.png');
    final cloudHeight = size.y * 0.8;
    backgroundCloud = SpriteComponent(
      sprite: bgCloud,
      size: Vector2(size.x, cloudHeight),
      position: Vector2(0, size.y - cloudHeight),
      priority: -10,
    )..opacity = 1.0; // đảm bảo mặc định là 1
    add(backgroundCloud!);

    // Mask bo tròn top
    cloudMask =
        RectangleComponent(
            position: Vector2(0, size.y - cloudHeight),
            size: Vector2(size.x, 40),
            priority: -9,
          )
          ..paint = (Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black54, Colors.transparent],
            ).createShader(Rect.fromLTWH(0, 0, size.x, 40)));
    add(cloudMask!);
  }

  /// Chỉ thay component bên trong vùng host (không đụng background, header…)
  Future<void> showInHost(PositionComponent child) async {
    // remove child cũ nếu có
    if (contentHost.children.isNotEmpty) {
      for (final c in List<PositionComponent>.from(contentHost.children)) {
        c.removeFromParent();
      }
    }
    // đảm bảo kích thước khớp host
    child
      ..position = Vector2.zero()
      ..size = contentHost.size
      ..anchor = Anchor.topLeft
      ..priority = 0;

    await contentHost.add(child);
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    // … phần resize background như bạn đã có …

    // đặt host đúng vị trí & kích thước vùng Home trước đây
    contentHost
      ..size =
          Vector2(canvasSize.x, 400) // cao 400 như HomeComponent
      ..position = Vector2(0, canvasSize.y - 550);
  }

  // ===== Nếu vẫn muốn giữ switchToScreen cho "đổi cả màn" thì sửa fade-out an toàn
  // ===== Nếu vẫn muốn giữ switchToScreen cho "đổi cả màn" thì sửa fade-out an toàn
}

// ===================================================================
// 🧩 TIỆN ÍCH TAP AREA (click cho mọi component dễ dàng)
// ===================================================================
class TapArea extends Component with TapCallbacks {
  final Future<void> Function()? onTap;
  TapArea({this.onTap});

  @override
  void onTapDown(TapDownEvent event) {
    if (onTap != null) {
      onTap!();
    }
  }
}
