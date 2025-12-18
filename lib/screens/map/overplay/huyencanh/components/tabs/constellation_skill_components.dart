import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/book_slot.dart';
import 'package:tu_tien_game/components/items/circular_book_slot.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/fate_component.dart';

// ======================== CONSTELLATION SKILL COMPONENT ========================
class ConstellationSkillComponent extends PositionComponent with TapCallbacks {
  ConstellationSkill? skill;
  Function(ConstellationSkillComponent)? onAssignSkill;

  ConstellationSkillComponent(this.skill);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ✅ thêm vùng click (quan trọng!)
    add(RectangleHitbox());

    final icon = CircularBookSlot(
      itemKey: skill?.itemKey ?? 'empty_slot',
      owned: skill?.owned ?? false,
      // slotSize: 60,
      size: skill?.level ?? 0,
      level: skill?.level ?? 0,
    )..anchor = Anchor.center;
    add(icon);

    // final nameText = TextComponent(
    //   text: skill?.name ?? 'Chọn công pháp',
    //   anchor: Anchor.topCenter,
    //   position: Vector2(0, 40),
    //   textRenderer: TextPaint(
    //     style: TextStyle(
    //       color: skill != null ? Colors.white : Colors.white38,
    //       fontSize: 12,
    //     ),
    //   ),
    // );
    // add(nameText);
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    if (onAssignSkill != null) onAssignSkill!(this);
  }
}

// ======================== SKILL OPTION COMPONENT ========================
class SkillOption extends PositionComponent with TapCallbacks {
  final ConstellationSkill skill;
  final ConstellationSkillComponent targetSlot;
  final VoidCallback onClose;

  SkillOption({
    required this.skill,
    required this.targetSlot,
    required this.onClose,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ✅ vùng tap cho mỗi lựa chọn
    add(RectangleHitbox());

    // Text hiển thị tên skill
    add(
      TextComponent(
        text: skill.name,
        anchor: Anchor.center,
        position: size / 2,
        textRenderer: TextPaint(
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);

    // Gán skill vào slot
    targetSlot.skill = skill;
    for (final child in List<Component>.from(targetSlot.children)) {
      targetSlot.remove(child);
    }
    targetSlot.onLoad();

    // Đóng picker
    onClose();
  }
}

// ======================== SKILLS PICKER COMPONENT ========================
class SkillsPicker extends PositionComponent {
  final ConstellationSkillComponent targetSlot;
  final List<ConstellationSkill> availableSkills;
  final Function()? onClose;

  SkillsPicker({
    required this.targetSlot,
    required this.availableSkills,
    required Vector2 position,
    required Vector2 size,
    this.onClose,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Background mờ
    add(
      RectangleComponent(
        size: size,
        paint: Paint()..color = Colors.black.withOpacity(0.8),
      ),
    );

    // Title
    add(
      TextComponent(
        text: 'Chọn công pháp',
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 10),
        textRenderer: TextPaint(
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );

    // Skill options
    double startY = 40;
    for (final skill in availableSkills) {
      final option = SkillOption(
        skill: skill,
        targetSlot: targetSlot,
        onClose: () {
          removeFromParent(); // tự remove chính picker
          if (onClose != null) onClose!(); // gọi callback ngoài nếu có
        },
        position: Vector2(0, startY),
        size: Vector2(size.x, 30),
      );
      add(option);
      startY += 35;
    }
  }
}
