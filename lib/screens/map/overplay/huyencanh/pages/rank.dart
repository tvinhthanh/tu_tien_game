// ===================== XẾP HẠNG =====================
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/models/player/player_rank.dart';
import 'package:tu_tien_game/models/player/player_rank_data.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/hub_fighter.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ranking/ranking_item.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ranking/top_rank.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/rounder_button.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';

class XepHangScreen extends BaseMenuScreen {
  late FighterHud hud;
  final data = RankingResponse.fromJson(fakeDataPlayerRanking);

  XepHangScreen({VoidCallback? onBack})
    : super(
        screenTitle: 'Xếp hạng',
        primaryColor: Colors.amber,
        onBackToHome: onBack,
      );

  @override
  Future<void> buildContent(PositionComponent host, Vector2 hostSize) async {
    const double myRankH = 80;
    const double buttonsH = 50;
    const double gapButtons = 12; // khoảng cách giữa 2 nút
    const double bottomMargin = 16; // cách mép đáy

    add(
      TitleWithBackground(title: 'Xếp hạng', hostSize: size)
        ..anchor = Anchor.center
        ..position = Vector2(size.x / 2 - 200, -40),
    );

    const double rowH = 60;
    const double listBottomPadding = 50;

    // ==== DANH SÁCH TOÀN BỘ (bao gồm myRank theo thứ hạng thật) ====
    final allPlayers = List<PlayerRank>.from(data.ranking);

    // Tìm vị trí chèn myRank dựa trên điểm
    int myRankIndex = allPlayers.indexWhere(
      (p) => data.myRank.points > p.points,
    );
    if (myRankIndex == -1) {
      myRankIndex = allPlayers.length; // điểm thấp nhất => cuối danh sách
    }

    // Nếu myRank chưa có trong list, chèn vào đúng vị trí
    if (!allPlayers.any((p) => p.id == data.myRank.id)) {
      allPlayers.insert(myRankIndex, data.myRank);
    }

    // Scroll list hiển thị tất cả player
    final scrollContainer =
        ScrollableRankingList(
            players: allPlayers,
            rowHeight: rowH,
            containerWidth: hostSize.x,
            containerHeight: hostSize.y - 100 - listBottomPadding + rowH,
            onChallenge: _onChallenge,
          )
          ..anchor = Anchor.topLeft
          ..position = Vector2(0, 20);

    await host.add(scrollContainer);
    data.myRank.rank = myRankIndex + 1; // cập nhật thứ hạng thật
    // ==== HẠNG CỦA BẠN CỐ ĐỊNH DƯỚI CÙNG ====
    final myRankComponent =
        PlayerRankItemComponent(
            data: data.myRank,
            width: hostSize.x * 0.9,
            height: 80,
            onChallenge: _onChallenge,
            showChallengeButton: false,
          )
          ..anchor = Anchor.bottomCenter
          ..position = Vector2(hostSize.x / 2, hostSize.y);

    await host.add(myRankComponent);
    final double rowWidth = hostSize.x * 0.75;
    final double btnW = (rowWidth - gapButtons) / 2;
    final double btnH = buttonsH;

    final buttonsRow = PositionComponent(size: Vector2(rowWidth, btnH))
      ..anchor = Anchor.bottomCenter
      ..position = Vector2(hostSize.x / 2 + 20, hostSize.y + 40);

    // Nút trái: Thách đấu
    buttonsRow.add(
      RoundedButtonComponent(
        position: Vector2(0, 0),
        size: Vector2(btnW, btnH),
        startColor: const Color(0xFF42A5F5), // xanh biển nhạt
        endColor: const Color(0xFF1976D2), // xanh lam đậm
        text: 'Thách đấu',
        onPressed: () {
          // tuỳ bạn: có thể mở danh sách chọn đối thủ, hoặc dùng myRank/top1...
          print('Nhấn "Thách đấu"');
        },
      ),
    );

    // Nút phải: Thách đấu nhóm
    buttonsRow.add(
      RoundedButtonComponent(
        position: Vector2(btnW + gapButtons, 0),
        size: Vector2(btnW, btnH),
        startColor: const Color(0xFF42A5F5), // xanh biển nhạt
        endColor: const Color(0xFF1976D2), // xanh lam đậm
        text: 'Thách đấu nhóm',
        onPressed: _onChallengeGroup, // tách callback riêng cho rõ nghĩa
      ),
    );

    await host.add(buttonsRow);
  }

  void _onChallenge(PlayerRank player) {
    print('Thách đấu: ${player.name}');
    // TODO: Show challenge dialog or navigate to battle
  }

  void _onChallengeGroup() {
    print('Thách đấu nhóm');
    // TODO: mở UI chọn nhóm, hoặc vào màn PvP nhóm
  }
}

// ===================== SCROLLABLE RANKING LIST =====================
class ScrollableRankingList extends PositionComponent with DragCallbacks {
  final List<PlayerRank> players;
  final double rowHeight;
  final double containerWidth;
  final double containerHeight;
  final Function(PlayerRank) onChallenge;

  late PositionComponent contentContainer;
  late ClipComponent clipper;

  double scrollOffset = 0;
  double maxScrollOffset = 0;

  // Smooth scrolling
  double scrollVelocity = 0;
  static const double friction = 0.92;
  DateTime? lastDragTime;

  ScrollableRankingList({
    required this.players,
    required this.rowHeight,
    required this.containerWidth,
    required this.containerHeight,
    required this.onChallenge,
  }) : super(size: Vector2(containerWidth, containerHeight));

  @override
  Future<void> onLoad() async {
    contentContainer = PositionComponent(position: Vector2.zero());

    double currentY = 0;

    // ==== TOP 3 podium (hiển thị ở đầu danh sách scroll) ====
    if (players.length >= 3) {
      final podium =
          TopRankPodiumComponent(
              first: players[0],
              second: players[1],
              third: players[2],
              onChallenge: onChallenge,
            )
            ..anchor = Anchor.topCenter
            ..position = Vector2(containerWidth / 2, currentY + 20);

      await contentContainer.add(podium);
      currentY += 200; // chiều cao podium
    }

    // ==== DANH SÁCH 4+ ====
    for (var i = 3; i < players.length; i++) {
      final row =
          PlayerRankItemComponent(
              data: players[i],
              width: containerWidth,
              height: rowHeight,
              onChallenge: onChallenge,
            )
            ..anchor = Anchor.topLeft
            ..position = Vector2(0, currentY);

      await contentContainer.add(row);
      currentY += rowHeight;
    }

    // ==== TÍNH MAX SCROLL ====
    final totalContentHeight = currentY;
    maxScrollOffset = (totalContentHeight - containerHeight).clamp(
      0,
      double.infinity,
    );

    // ==== CLIPPER ====
    clipper = ClipComponent.rectangle(
      size: Vector2(containerWidth, containerHeight),
    );
    clipper.add(contentContainer);
    add(clipper);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (scrollVelocity.abs() > 0.1) {
      scrollOffset -= scrollVelocity * dt;
      scrollVelocity *= friction;

      scrollOffset = scrollOffset.clamp(0, maxScrollOffset);
      contentContainer.position = Vector2(0, -scrollOffset);
    } else {
      scrollVelocity = 0;
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    scrollVelocity = 0;
    lastDragTime = DateTime.now();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final dy = event.localDelta.y;
    scrollOffset -= dy;
    scrollOffset = scrollOffset.clamp(0, maxScrollOffset);

    contentContainer.position = Vector2(0, -scrollOffset);

    if (lastDragTime != null) {
      final timeDiff = DateTime.now().difference(lastDragTime!).inMilliseconds;
      if (timeDiff > 0) {
        scrollVelocity = dy / timeDiff * 1000;
      }
    }

    lastDragTime = DateTime.now();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    lastDragTime = null;
  }
}
