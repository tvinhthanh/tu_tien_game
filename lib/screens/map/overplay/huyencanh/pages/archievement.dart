// ===================== THÀNH TÍCH =====================
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/models/combat/battle_log.dart';
import 'package:tu_tien_game/models/combat/fake_log.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/battle_log_item_component.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/hub_fighter.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';

class ThanhTichScreen extends BaseMenuScreen {
  late FighterHud hud;
  final logs = BattleLog.listFromJson(fakeBattleLogsJson);

  ThanhTichScreen({VoidCallback? onBack})
    : super(
        screenTitle: 'Thành Tích',
        primaryColor: Colors.amber,
        onBackToHome: onBack,
      );

  @override
  Future<void> buildContent(PositionComponent host, Vector2 hostSize) async {
    hud = FighterHud(fighterPoint: 9105)
      ..priority = 1000
      ..anchor = Anchor.topLeft
      ..position = Vector2(size.x / 2 + 120, -40);

    add(hud);

    add(
      TitleWithBackground(title: 'Chiến tích', hostSize: size)
        ..anchor = Anchor.topLeft
        ..position = Vector2(size.x / 2 - 200 + hud.size.x + 8, -40),
    );

    host.add(
      TextBoxComponent(
        text:
            'Người tu tiên có thể gửi lời mời thách đấu với những người tu luyện khác. '
            'Nếu giành chiến thắng sẽ cướp được một lượng tu vi nhất định của đối tượng '
            'và tăng thêm 200 tinh thần chiến đấu; nếu thất bại sẽ tăng thêm 100 tinh thần chiến đấu.',
        anchor: Anchor.topCenter,
        position: Vector2(hostSize.x / 2, 0),
        boxConfig: TextBoxConfig(maxWidth: hostSize.x * 0.9, timePerChar: 0),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );

    const double listStartY = 120;
    const double rowH = 80;
    const double listBottomPadding = 60; // để chừa chỗ cho text phía dưới

    // Tạo scrollable container cho logs
    final scrollContainer =
        ScrollableBattleLogList(
            logs: logs.take(60).toList(), // lấy tối đa 60 logs
            rowHeight: rowH,
            containerWidth: hostSize.x,
            containerHeight: hostSize.y - listStartY - listBottomPadding,
          )
          ..anchor = Anchor.topLeft
          ..position = Vector2(0, listStartY);

    await host.add(scrollContainer);

    host.add(
      TextBoxComponent(
        text: 'Chỉ hiển thị 60 chiến tích gần nhất của kỷ nguyên hiện tại',
        anchor: Anchor.topCenter,
        position: Vector2(hostSize.x / 2, hostSize.y - 60),
        boxConfig: TextBoxConfig(maxWidth: hostSize.x * 0.9, timePerChar: 0),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// Component riêng để handle scroll
class ScrollableBattleLogList extends PositionComponent with DragCallbacks {
  final List<BattleLog> logs;
  final double rowHeight;
  final double containerWidth;
  final double containerHeight;

  late PositionComponent contentContainer;
  late ClipComponent clipper;

  double scrollOffset = 0;
  double maxScrollOffset = 0;

  // Cho scroll mượt hơn
  double scrollVelocity = 0;
  static const double friction = 0.92;
  double? lastDragY;
  DateTime? lastDragTime;

  ScrollableBattleLogList({
    required this.logs,
    required this.rowHeight,
    required this.containerWidth,
    required this.containerHeight,
  }) : super(size: Vector2(containerWidth, containerHeight));

  @override
  Future<void> onLoad() async {
    // Tạo container chứa tất cả các log items
    contentContainer = PositionComponent(
      position: Vector2.zero(),
      anchor: Anchor.topLeft,
    );

    // Thêm tất cả battle logs vào container
    for (var i = 0; i < logs.length; i++) {
      final row =
          BattleLogItemComponent(
              data: logs[i],
              width: containerWidth,
              height: rowHeight,
            )
            ..anchor = Anchor.topLeft
            ..position = Vector2(0, i * rowHeight);

      await contentContainer.add(row);
    }

    // Tính toán max scroll
    final totalContentHeight = logs.length * rowHeight;
    maxScrollOffset = (totalContentHeight - containerHeight).clamp(
      0,
      double.infinity,
    );

    // Tạo clipper để chỉ hiển thị phần trong viewport
    clipper = ClipComponent.rectangle(
      size: Vector2(containerWidth, containerHeight),
    );

    clipper.add(contentContainer);
    add(clipper);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Apply velocity với friction cho smooth scrolling
    if (scrollVelocity.abs() > 0.1) {
      scrollOffset -= scrollVelocity * dt;
      scrollVelocity *= friction;

      // Clamp scroll offset
      scrollOffset = scrollOffset.clamp(0, maxScrollOffset);
      contentContainer.position = Vector2(0, -scrollOffset);
    } else {
      scrollVelocity = 0;
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    scrollVelocity = 0; // Dừng momentum khi bắt đầu drag
    lastDragY = 0;
    lastDragTime = DateTime.now();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final dy = event.localDelta.y;
    scrollOffset -= dy;
    scrollOffset = scrollOffset.clamp(0, maxScrollOffset);

    contentContainer.position = Vector2(0, -scrollOffset);

    // Tính velocity cho momentum dựa trên delta
    if (lastDragTime != null) {
      final timeDiff = DateTime.now().difference(lastDragTime!).inMilliseconds;
      if (timeDiff > 0) {
        scrollVelocity = dy / timeDiff * 1000; // pixel per second
      }
    }

    lastDragTime = DateTime.now();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    lastDragY = null;
    lastDragTime = null;
    // scrollVelocity sẽ tự tiếp tục trong update()
  }
}
