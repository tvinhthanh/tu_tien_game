// top_rank_podium_component.dart
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/models/player/player_rank.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/circle_avatar.dart';

/// Bục xếp hạng Top 3 - phiên bản thu nhỏ
class TopRankPodiumComponent extends PositionComponent {
  final PlayerRank first;
  final PlayerRank second;
  final PlayerRank third;
  final Function(PlayerRank) onChallenge;

  TopRankPodiumComponent({
    required this.first,
    required this.second,
    required this.third,
    required this.onChallenge,
  }) : super(size: Vector2(300, 140));

  @override
  Future<void> onLoad() async {
    await add(
      TopPlayerCard(
          player: second,
          cardColor: const Color(0xFF4A4A4A),
          rankBadge: 'No.2',
          cardWidth: 85,
          cardHeight: 120,
          onChallenge: onChallenge,
        )
        ..anchor = Anchor.topLeft
        ..position = Vector2(0, 18),
    );

    await add(
      TopPlayerCard(
          player: first,
          cardColor: const Color(0xFFB8860B),
          rankBadge: 'No.1',
          cardWidth: 95,
          cardHeight: 130,
          onChallenge: onChallenge,
        )
        ..anchor = Anchor.topLeft
        ..position = Vector2(102, 0),
    );

    await add(
      TopPlayerCard(
          player: third,
          cardColor: const Color(0xFF4A6A8A),
          rankBadge: 'No.3',
          cardWidth: 85,
          cardHeight: 120,
          onChallenge: onChallenge,
        )
        ..anchor = Anchor.topLeft
        ..position = Vector2(205, 18),
    );
  }
}

/// Card top người chơi (có chấm mực dưới rank + avatar thật)
class TopPlayerCard extends PositionComponent {
  final PlayerRank player;
  final Color cardColor;
  final String rankBadge;
  final double cardWidth;
  final double cardHeight;
  final Function(PlayerRank) onChallenge;

  late TextPaint namePaint;
  late TextPaint pointsPaint;
  late TextPaint levelPaint;
  late TextPaint rankPaint;

  TopPlayerCard({
    required this.player,
    required this.cardColor,
    required this.rankBadge,
    required this.cardWidth,
    required this.cardHeight,
    required this.onChallenge,
  }) : super(size: Vector2(cardWidth, cardHeight));

  @override
  Future<void> onLoad() async {
    namePaint = TextPaint(
      style: const TextStyle(
        fontSize: 9,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
    pointsPaint = TextPaint(
      style: const TextStyle(
        fontSize: 8,
        color: Color(0xFFFFD700),
        fontWeight: FontWeight.w600,
      ),
    );
    levelPaint = TextPaint(
      style: const TextStyle(fontSize: 7, color: Colors.white70),
    );
    rankPaint = TextPaint(
      style: const TextStyle(
        fontSize: 9,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    // === Avatar thật ===
    final avatarY = 38.0;
    add(
      CircleAvatarComponent(imagePath: player.avatar, radius: 18)
        ..anchor = Anchor.center
        ..position = Vector2(cardWidth / 2, avatarY),
    );

    // === Nút thách đấu ===
    final challengeButton =
        ChallengeButton(
            onPressed: () => onChallenge(player),
            width: cardWidth - 10,
            height: 20,
          )
          ..anchor = Anchor.center
          ..position = Vector2(cardWidth / 2, cardHeight - 12);
    await add(challengeButton);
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

    // Nền card
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, cardWidth, cardHeight),
          const Radius.circular(6),
        ),
      );
    final paintBg = Paint()
      ..color = cardColor.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paintBg);

    // Rank badge text
    rankPaint.render(canvas, rankBadge, Vector2(cardWidth / 2 - 12, 5));

    // Điểm
    pointsPaint.render(
      canvas,
      '⚔️ ${player.points}',
      Vector2(cardWidth / 2 - 20, 64),
    );

    // Tên người chơi
    final nameTp = namePaint.toTextPainter(player.name);
    nameTp.layout();
    nameTp.paint(canvas, Offset((cardWidth - nameTp.width) / 2, 75));

    // === 🌟 Hiển thị level theo giai đoạn ===
    final levelText = getLevelStage(player.level ?? 1);
    final levelTp = levelPaint.toTextPainter(levelText);
    levelTp.layout();
    levelTp.paint(canvas, Offset((cardWidth - levelTp.width) / 2, 86));
  }
}

/// Nút thách đấu nhỏ
class ChallengeButton extends PositionComponent with TapCallbacks {
  final VoidCallback onPressed;
  final double width;
  final double height;
  bool isPressed = false;

  late TextPaint textPaint;

  ChallengeButton({required this.onPressed, this.width = 60, this.height = 20})
    : super(size: Vector2(width, height));

  @override
  Future<void> onLoad() async {
    textPaint = TextPaint(
      style: const TextStyle(
        fontSize: 9,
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
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      paint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()
        ..color = Colors.black.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    const text = 'Thách đấu';
    final tp = textPaint.toTextPainter(text);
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
