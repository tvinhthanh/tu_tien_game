import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:tu_tien_game/components/items/circular_book_slot.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';

// ===================== MODEL CLASSES =====================

class ConstellationSkill {
  final String id;
  final String itemKey;
  final double x;
  final double y;
  final bool owned;
  final int level;
  final String name;

  ConstellationSkill({
    required this.id,
    required this.itemKey,
    required this.x,
    required this.y,
    required this.owned,
    required this.level,
    required this.name,
  });

  Vector2 getPosition() => Vector2(x, y);
}

// ✅ THÊM ENUM NÀY Ở ĐẦU FILE (nếu chưa có)
enum ItemTier { tienGiai, diaGiai, huyenGiai, hoangGiai }

// ✅ UPDATE GridItem class - THAY THẾ ĐỊNH NGHĨA CŨ
class GridItem {
  final String itemKey;
  final String name;
  final int level;
  final int maxCount; // GIỮ NGUYÊN tên field này
  final bool owned;
  int currentCount;
  final ItemTier tier; // ✅ THÊM tier

  GridItem(
    this.itemKey,
    this.name,
    this.level,
    this.maxCount,
    this.owned, {
    this.currentCount = 0,
    this.tier = ItemTier.tienGiai, // ✅ THÊM parameter này
  });

  // ✅ THÊM getter để compatible với code dùng maxLevel
  int get maxLevel => maxCount;
}
// ===================== UI COMPONENTS =====================

class ConstellationBackground extends SpriteComponent with HasGameRef {
  final String backgroundAsset;

  ConstellationBackground({required this.backgroundAsset});

  @override
  Future<void> onLoad() async {
    sprite = await gameRef.loadSprite(backgroundAsset);
  }
}

class CenterDescriptionText extends PositionComponent {
  @override
  Future<void> onLoad() async {
    // ======= TIÊU ĐỀ "Hiệu Quả" =======
    // Viền đen
    final titleOutline =
        TextComponent(
            text: 'Hiệu Quả',
            textRenderer: TextPaint(
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'ThuPhapGiaoLong',
                fontWeight: FontWeight.w400,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 5
                  ..color = Colors.black,
              ),
            ),
          )
          ..anchor = Anchor.center
          ..position = Vector2(0, -30);
    add(titleOutline);

    // Chữ trắng bên trong
    final titleFill =
        TextComponent(
            text: 'Hiệu Quả',
            textRenderer: TextPaint(
              style: const TextStyle(
                fontSize: 24,
                fontFamily: 'ThuPhapGiaoLong',
                fontWeight: FontWeight.w400,
                color: Colors.white,
                decoration: TextDecoration.none,
              ),
            ),
          )
          ..anchor = Anchor.center
          ..position = Vector2(0, -30);
    add(titleFill);

    // ======= DÒNG MÔ TẢ =======
    final descLines = [
      {
        'text': 'Trong đại hội anh hùng, sức chiến tăng 7%',
        'color': const Color(0xFFFFEB70),
      },
      {
        'text':
            'Khi thử thách với người chơi\nvà sử dụng tiên thuật hệ họa\nsức chiến đấu tăng 15000',
        'color': Colors.white,
      },
      {'text': 'Sức chiến đấu tăng 15000', 'color': const Color(0xFFFFB14D)},
      {'text': 'Mỗi giây nhận thêm 2 tu vi', 'color': const Color(0xFFFFEB70)},
    ];

    double startY = -10;
    for (final line in descLines) {
      final desc =
          TextComponent(
              text: line['text']! as String,
              textRenderer: TextPaint(
                style: TextStyle(
                  color: line['color']! as Color,
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
            ..anchor = Anchor.center
            ..position = Vector2(0, startY);
      startY += 40;
      add(desc);
    }
  }
}

class ConstellationSkillComponent extends PositionComponent with TapCallbacks {
  final ConstellationSkill skill;
  late CircularBookSlot bookSlot;

  ConstellationSkillComponent(this.skill);

  @override
  Future<void> onLoad() async {
    bookSlot = CircularBookSlot(
      itemKey: skill.itemKey,
      size: 60,
      owned: skill.owned,
      level: skill.level,
    );
    add(bookSlot);
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('Tapped skill: ${skill.name}');
    // Add skill tap logic here
  }
}

class SectionHeader extends PositionComponent {
  final String title;

  SectionHeader({required this.title});

  @override
  Future<void> onLoad() async {
    // Left line
    final leftLine =
        RectangleComponent(
            size: Vector2(100, 2),
            paint: Paint()..color = Colors.orange,
          )
          ..anchor = Anchor.centerRight
          ..position = Vector2(-60, 0);
    add(leftLine);

    // Title text
    final titleText = TextComponent(
      text: title,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.orange,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    )..anchor = Anchor.center;
    add(titleText);

    // Right line
    final rightLine =
        RectangleComponent(
            size: Vector2(100, 2),
            paint: Paint()..color = Colors.orange,
          )
          ..anchor = Anchor.centerLeft
          ..position = Vector2(60, 0);
    add(rightLine);
  }
}

class GridItemSlot extends PositionComponent with TapCallbacks, HasGameRef {
  final GridItem item;
  late CircularBookSlot bookSlot;

  GridItemSlot(this.item) : super(size: Vector2(80, 110));

  @override
  Future<void> onLoad() async {
    // Book slot
    bookSlot =
        CircularBookSlot(
            itemKey: item.itemKey,
            size: 70,
            owned: item.owned,
            level: item.level,
          )
          ..anchor = Anchor.center
          ..position = Vector2(size.x / 2, 35);
    add(bookSlot);

    // Level badge
    final levelBadge =
        CircleComponent(radius: 12, paint: Paint()..color = Colors.orange)
          ..anchor = Anchor.center
          ..position = Vector2(size.x - 10, 10);

    final levelText =
        TextComponent(
            text: '${item.level}',
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
          ..anchor = Anchor.center
          ..position = Vector2(size.x - 10, 10);

    add(levelBadge);
    add(levelText);

    // Item name
    final nameText =
        TextComponent(
            text: item.name,
            textRenderer: TextPaint(
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          )
          ..anchor = Anchor.center
          ..position = Vector2(size.x / 2, 85);
    add(nameText);

    // Price
    final priceText =
        TextComponent(
            text: '🪙${item.currentCount}/${item.maxCount}',
            textRenderer: TextPaint(
              style: const TextStyle(color: Colors.orange, fontSize: 11),
            ),
          )
          ..anchor = Anchor.center
          ..position = Vector2(size.x / 2, 98);
    add(priceText);
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('Tapped grid item: ${item.name}');
    // Add item tap logic here
  }
}

// ===================== FIXED TAB BUTTON WITH TAP SUPPORT =====================
class TabButton extends RectangleComponent with HasGameRef, TapCallbacks {
  final String text;
  final bool isActive;
  final VoidCallback onTap;
  late TitleWithBackground _titleComponent; // ← Changed from TextComponent
  final Vector2 hostSize; // ← NEW: Added hostSize parameter

  TabButton({
    required this.text,
    required this.isActive,
    required this.onTap,
    required this.hostSize,
  }) : super(
         size: Vector2(120, 40),
         paint: Paint()..color = Colors.transparent,
       );

  @override
  Future<void> onLoad() async {
    // Update background color based on active state
    paint = Paint()
      ..color = isActive
          ? Colors.orange.withOpacity(0.8)
          : Colors.grey.withOpacity(0.3);

    _titleComponent = TitleWithBackground(title: text, hostSize: hostSize)
      ..anchor = Anchor.center
      ..position = Vector2(size.x / 2, size.y / 2);

    add(_titleComponent);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw border
    final borderPaint = Paint()
      ..color = isActive ? Colors.orange : Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(20),
    );
    canvas.drawRRect(rect, borderPaint);
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Call the onTap callback when button is tapped
    onTap();
  }
}

// ===================== SCROLLABLE CONTENT WITH FIXED SCROLLING =====================
class ScrollableContent extends PositionComponent
    with HasGameRef, DragCallbacks {
  double scrollY = 0;
  final double contentHeight;
  final double viewportHeight;

  // Momentum scrolling
  double _velocity = 0;
  static const double _friction = 0.95;
  static const double _minVelocity = 0.5;

  ScrollableContent({
    required this.contentHeight,
    required this.viewportHeight,
  });

  @override
  void onDragStart(DragStartEvent event) {
    _velocity = 0; // Stop any momentum scrolling
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    // Use localDelta to update scroll position
    // Negative delta.y for natural scrolling (drag down = scroll up)
    scrollY -= event.localDelta.y;

    // Clamp scroll position
    final maxScroll = math.max(0.0, contentHeight - viewportHeight);
    scrollY = scrollY.clamp(0.0, maxScroll);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    // Calculate velocity for momentum scrolling
    if (event.velocity.y.abs() > 100) {
      _velocity = -event.velocity.y / 10; // Convert to scroll units
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Apply momentum scrolling
    if (_velocity.abs() > _minVelocity) {
      scrollY += _velocity * dt * 60; // Scale by frame rate

      // Clamp scroll position
      final maxScroll = math.max(0.0, contentHeight - viewportHeight);

      // Bounce back if over-scrolled
      if (scrollY < 0) {
        scrollY = 0;
        _velocity = 0;
      } else if (scrollY > maxScroll) {
        scrollY = maxScroll;
        _velocity = 0;
      } else {
        // Apply friction
        _velocity *= _friction;
      }
    } else {
      _velocity = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    // Clip the viewport
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.x, viewportHeight));

    // Translate for scroll offset
    canvas.translate(0, -scrollY);

    // Render children with scroll offset
    super.render(canvas);

    canvas.restore();
  }

  void scroll(double deltaY) {
    scrollY += deltaY;

    final maxScroll = math.max(0.0, contentHeight - viewportHeight);
    scrollY = scrollY.clamp(0.0, maxScroll);
  }

  // Manual scroll methods (for buttons if needed)
  void scrollUp() {
    scroll(-50); // Scroll up by 50px
  }

  void scrollDown() {
    scroll(50); // Scroll down by 50px
  }
}

// ===================== BACKWARD COMPATIBILITY =====================
// Keep old classes for other files that might reference them

class SkillNode {
  final String id;
  final String itemKey;
  final double? angle; // in degrees
  final double? radius;
  final Vector2? position;
  final bool owned;
  final bool isCenter;

  SkillNode({
    required this.id,
    required this.itemKey,
    this.angle,
    this.radius,
    this.position,
    this.owned = false,
    this.isCenter = false,
  });

  Vector2 getPosition() {
    if (position != null) return position!;
    if (angle != null && radius != null) {
      final radians = angle! * math.pi / 180;
      return Vector2(math.cos(radians) * radius!, math.sin(radians) * radius!);
    }
    return Vector2.zero();
  }
}

class SkillConnection {
  final String fromId;
  final String toId;

  SkillConnection(this.fromId, this.toId);
}

// Component to draw connection lines between skills (for compatibility)
class ConnectionLinesComponent extends PositionComponent {
  final List<SkillNode> nodes;
  final List<SkillConnection> connections;

  ConnectionLinesComponent(this.nodes, this.connections);

  @override
  void render(Canvas canvas) {
    final linePaint = Paint()
      ..color = Colors.brown.withOpacity(0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final activePaint = Paint()
      ..color = Colors.orange.withOpacity(0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Create position lookup map
    final positionMap = <String, Vector2>{};
    for (final node in nodes) {
      positionMap[node.id] = node.getPosition();
    }

    // Draw connection lines
    for (final connection in connections) {
      final fromPos = positionMap[connection.fromId];
      final toPos = positionMap[connection.toId];

      if (fromPos != null && toPos != null) {
        final fromNode = nodes.firstWhere((n) => n.id == connection.fromId);
        final toNode = nodes.firstWhere((n) => n.id == connection.toId);

        // Use active paint if both nodes are owned
        final paint = (fromNode.owned && toNode.owned)
            ? activePaint
            : linePaint;

        canvas.drawLine(
          Offset(fromPos.x, fromPos.y),
          Offset(toPos.x, toPos.y),
          paint,
        );
      }
    }
  }
}
