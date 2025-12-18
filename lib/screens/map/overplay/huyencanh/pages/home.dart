// home_component.dart
import 'dart:async'
    as async; // <-- dùng alias để tránh xung đột với Flame Timer
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flame_rive/flame_rive.dart';
import 'package:rive/rive.dart' as rive_lib;

// --- các import của project bạn (giữ nguyên) ---
import 'package:tu_tien_game/components/characters/character_assets.dart';
import 'package:tu_tien_game/models/combat/battle_log.dart';
import 'package:tu_tien_game/models/combat/fake_log.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/bot_menu.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/stat_bar.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/circle_avatar.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/exp_bar.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/rounder_button.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_game.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/archievement.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/beast_hunting.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/fate_cycle.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/five_element.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/rank.dart';

class HomeComponent extends PositionComponent {
  final String name;
  final CharacterGender gender;
  final CultivationLevel level;
  final int stage;
  final double expProgress;
  final int finedSpeed;

  late TopStatsHud hud;
  late HuyenCanhGame gameRef;
  late BotMenuComponent botMenu;

  final logs = BattleLog.listFromJson(fakeBattleLogsJson);
  final double listStartY = 320;
  final double rowH = 80;

  HomeComponent({
    required this.name,
    required this.gender,
    required this.level,
    required this.stage,
    required this.finedSpeed,
    this.expProgress = 0.65,
  });

  // để giữ ref tới component progressText (cần update)
  TextComponent? _processText;
  Component? _riveComponent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    gameRef = findGame() as HuyenCanhGame;

    if (size == Vector2.zero()) {
      size = Vector2(400, 400);
    }

    hud = TopStatsHud(atk: 126556599, hp: 100, linhCan: 50)
      ..priority = 1000
      ..anchor = Anchor.topCenter
      ..position = Vector2(size.x / 2, -40);
    add(hud);

    final characterImage = CharacterAssets.getCharacterImage(
      gender: gender.value,
      level: level.value,
    );

    final avatarCircle =
        CircleAvatarComponent(imagePath: characterImage, radius: 60)
          ..anchor = Anchor.topCenter
          ..position = Vector2(size.x / 2, 0);
    add(avatarCircle);

    add(
      TextComponent(
        text: name,
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 130),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            height: 1.0,
          ),
        ),
      ),
    );

    final levelText =
        '${level.shortName} - ${stage > 0 ? "Tầng $stage >" : "Sơ kỳ"}';
    add(
      TextComponent(
        text: levelText,
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 150),
        textRenderer: TextPaint(
          style: const TextStyle(color: Colors.black, fontSize: 12),
        ),
      ),
    );

    // Tẩu Hỏa Nhập Ma (thư pháp + viền)
    add(
      TextComponent(
        text: 'Tẩu Hỏa Nhập Ma',
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 170),
        textRenderer: TextPaint(
          style: TextStyle(
            fontFamily: 'ThuPhapGiaoLong',
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5
              ..color = Colors.black,
            fontSize: 26,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
    add(
      TextComponent(
        text: 'Tẩu Hỏa Nhập Ma',
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 170),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontFamily: 'ThuPhapGiaoLong',
            color: Colors.purpleAccent,
            fontSize: 26,
            fontWeight: FontWeight.w400,
            shadows: [
              Shadow(
                color: Colors.black54,
                offset: Offset(2, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );

    add(
      TextComponent(
        text: 'Tốc độ tu luyện 🔻 $finedSpeed %',
        anchor: Anchor.topCenter,
        position: Vector2(size.x / 2, 200),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            shadows: [
              Shadow(
                color: Colors.black54,
                offset: Offset(2, 2),
                blurRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );

    final buttonWidth = 160.0;
    final buttonHeight = 50.0;
    final buttonY = 220.0;

    // Nút "Bức Phá" (dùng RoundedButtonComponent của bạn)
    add(
      RoundedButtonComponent(
        position: Vector2(size.x / 2 - buttonWidth / 2, buttonY),
        size: Vector2(buttonWidth, buttonHeight),
        anchor: Anchor.topLeft,
        text: 'Bức Phá',
        startColor: const Color.fromARGB(15, 207, 181, 93),
        endColor: const Color.fromARGB(255, 219, 230, 70),
        // gọi hàm _confirm trong HomeComponent bằng closure
        onPressed: () => _confirm(),
      ),
    );

    add(
      ExpBarComponent(
          barWidth: 240,
          barHeight: 16,
          progress: 650 / 800,
          current: 650,
          maxValue: 800,
          showFraction: true,
          rightIconKeys: ['clockflame'],
          showRateLine: true,
          ratePillIconKey: 'tam',
          baseRate: 1,
          bonusRate: 0.10,
          unit: 'EXP/s',
        )
        ..anchor = Anchor.topCenter
        ..position = Vector2(size.x / 2, 280),
    );

    botMenu = BotMenuComponent(
      onMenuTap: (itemKey) => _handleMenuTap(itemKey),
      menuHeight: 50,
      spacing: 8,
    )..position = Vector2(size.x / 2, size.y - 50);
    add(botMenu);
  }

  // ============================
  // Hàm _confirm: load Rive -> play -> show progress
  // ============================
  Future<void> _confirm() async {
    // Xóa text cũ nếu có
    _processText?.removeFromParent();
    _processText = null;

    // 1️⃣ Load file rive
    final riveFile = await RiveFile.asset('assets/rive/NangCapCanhGioi.riv');
    final artboard = riveFile.mainArtboard;

    // 2️⃣ Tạo controller để trigger animation "Ani_NangCap1"
    final controller = rive_lib.SimpleAnimation('Ani_NangCap1');
    artboard.addController(controller);

    // 3️⃣ Hiển thị component rive trong game
    _riveComponent = RiveComponent(
      artboard: artboard,
      position: Vector2(size.x / 2, size.y / 2 - 40),
      anchor: Anchor.center,
      size: Vector2(250, 250),
    );
    add(_riveComponent!);

    // 4️⃣ Đợi animation chạy trong khoảng thời gian nhất định
    await Future.delayed(const Duration(milliseconds: 2500));

    // 5️⃣ Gỡ animation
    _riveComponent?.removeFromParent();
    _riveComponent = null;

    // 6️⃣ Hiển thị progress text
    _processText = TextComponent(
      text: 'Đang khai mở sức mạnh... 0%',
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y / 2 + 80),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.orangeAccent,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 3),
          ],
        ),
      ),
    );
    add(_processText!);

    double progress = 0.0;

    // 7️⃣ Cập nhật tiến trình (tăng dần 0 → 100%)
    final timer = async.Timer.periodic(const Duration(milliseconds: 300), (t) {
      progress += 0.18;
      if (progress >= 1.0) {
        t.cancel();
        _processText?.text = '🎉 Bức Phá Thành Công 🎉';
        // _showSuccessAnimation();
      } else {
        final pct = (progress * 100).clamp(0, 100).toInt();
        _processText?.text = 'Đang khai mở $pct%...';
      }
    });
  }

  void _handleMenuTap(String key) {
    void open(BaseMenuScreen screen) {
      screen.onBackToHome = () {
        gameRef.showInHost(
          HomeComponent(
            name: name,
            gender: gender,
            level: level,
            stage: stage,
            expProgress: expProgress,
            finedSpeed: finedSpeed,
          ),
        );
      };
      gameRef.showInHost(screen);
      gameRef.openMenuScreen(screen);
    }

    switch (key) {
      case 'thanhtich':
        open(ThanhTichScreen());
        break;
      case 'nguhanh':
        open(NguHanhScreen());
        break;
      case 'xephang':
        open(XepHangScreen());
        break;
      case 'dietthu':
        open(DietThuScreen());
        break;
      case 'vido':
        open(MenhLuanScreen());
        break;
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    size = Vector2(canvasSize.x, 400);
    if (children.contains(botMenu)) {
      botMenu.position = Vector2(size.x / 2, size.y - 50);
    }
  }
}
