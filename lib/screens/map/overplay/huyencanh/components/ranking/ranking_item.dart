import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/models/player/player_rank.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/circle_avatar.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart'; // nơi chứa GetMiniIcon + spriteAtImageRect

/// Component hiển thị thông tin một người chơi trong danh sách xếp hạng
/// Layout: [Rank + Icon outlinepointer] [Avatar] [Name] [Points] [Challenge Button]
class PlayerRankItemComponent extends PositionComponent with HasGameRef {
  final PlayerRank data;
  final double width;
  final double height;
  final Function(PlayerRank) onChallenge;
  final bool showChallengeButton;

  late TextPaint namePaint;
  late TextPaint levelPaint;
  late TextPaint pointsPaint;
  late TextPaint rankPaint;

  PlayerRankItemComponent({
    required this.data,
    required this.width,
    required this.height,
    required this.onChallenge,
    this.showChallengeButton = true,
  }) : super(size: Vector2(width, height));

  @override
  Future<void> onLoad() async {
    // === Text style
    namePaint = TextPaint(
      style: const TextStyle(
        fontSize: 15,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );

    // // === Level ngay dưới tên (hiển thị theo giai đoạn)
    // final levelText = getLevelStage(data.level);
    levelPaint = TextPaint(
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black, // đổi sang đen cho dễ nhìn
        fontWeight: FontWeight.w600,
      ),
    );

    pointsPaint = TextPaint(
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFFFFD700),
        fontWeight: FontWeight.w600,
      ),
    );

    rankPaint = TextPaint(
      style: const TextStyle(
        fontSize: 15,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    );

    // === 🏅 Rank badge
    final badge =
        await RankBadgeComponent(
            rank: data.rank,
            rankPaint: rankPaint,
            gameRef: gameRef,
          )
          ..anchor = Anchor.center
          ..position = Vector2(26, height / 2);

    add(badge);

    // === 🧙 Avatar
    add(
      CircleAvatarComponent(imagePath: data.avatar, radius: 20)
        ..anchor = Anchor.center
        ..position = Vector2(60, height / 2),
    );

    // === ⚔️ Nút Thách đấu
    if (showChallengeButton) {
      final challengeButton =
          ChallengeButton(
              onPressed: () => onChallenge(data),
              width: 90,
              height: 30,
            )
            ..anchor = Anchor.centerRight
            ..position = Vector2(width - 10, height / 2);
      add(challengeButton);
    }
  }

  String getLevelStage(int lv) {
    String stage;

    if (lv >= 1 && lv <= 3) {
      stage = 'Sơ Kỳ';
    } else if (lv >= 4 && lv <= 6) {
      stage = 'Trung Kỳ';
    } else if (lv >= 7 && lv <= 9) {
      stage = 'Hậu Kỳ';
    } else if (lv == 10) {
      stage = 'Đại Viên Mãn';
    } else {
      stage = 'Vô Danh Cảnh'; // fallback nếu lv ngoài phạm vi
    }

    return 'Lv $lv $stage';
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // === Tên người chơi
    namePaint.render(canvas, data.name, Vector2(100, height / 2 - 12));

    // === Level ngay dưới tên
    final levelText = getLevelStage(data.level);
    levelPaint.render(canvas, levelText, Vector2(100, height / 2 + 4));

    // === Điểm
    pointsPaint.render(
      canvas,
      '⚔️ ${data.points}',
      Vector2(width * 0.55, height / 2 - 9),
    );
  }
}

/// 🎖️ Component hiển thị icon + số rank lồng vào nhau
class RankBadgeComponent extends PositionComponent {
  final int rank;
  final TextPaint rankPaint;
  final FlameGame gameRef;

  RankBadgeComponent({
    required this.rank,
    required this.rankPaint,
    required this.gameRef,
  });

  @override
  Future<void> onLoad() async {
    final image = await gameRef.images.load('items/IconMini.png');
    final coords = GetMiniIcon.getCoords('outlinepointer');
    if (coords == null) return;

    final sprite = await spriteAtImageRect(
      image,
      gridX: coords.item1,
      gridY: coords.item2,
      tileWidth: 284,
      tileHeight: 300,
    );

    final icon = SpriteComponent(
      sprite: sprite,
      size: Vector2(32, 32),
      anchor: Anchor.center,
    );
    add(icon);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final tp = rankPaint.toTextPainter('$rank');
    tp.layout();
    tp.paint(canvas, Offset(-tp.width / 2 - 4, -tp.height / 2));
  }
}

/// Nút "Thách đấu"
class ChallengeButton extends PositionComponent with TapCallbacks {
  final VoidCallback onPressed;
  final double width;
  final double height;
  bool isPressed = false;
  late TextPaint textPaint;

  ChallengeButton({required this.onPressed, this.width = 90, this.height = 30})
    : super(size: Vector2(width, height));

  @override
  Future<void> onLoad() async {
    textPaint = TextPaint(
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final rect = size.toRect();
    final paint = Paint()
      ..color = isPressed ? const Color(0xFFE0E0E0) : Colors.white
      ..style = PaintingStyle.fill;

    // Nền nút
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      paint,
    );

    // Viền
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      Paint()
        ..color = Colors.black.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Label
    const label = 'Thách đấu';
    final tp = textPaint.toTextPainter(label);
    tp.layout();
    tp.paint(canvas, Offset((width - tp.width) / 2, (height - tp.height) / 2));
  }

  @override
  void onTapDown(TapDownEvent event) => isPressed = true;

  @override
  void onTapUp(TapUpEvent event) {
    isPressed = false;
    onPressed();
  }

  @override
  void onTapCancel(TapCancelEvent event) => isPressed = false;
}
