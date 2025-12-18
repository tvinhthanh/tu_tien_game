import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_flatform.dart';
import 'package:tu_tien_game/widgets/character/character_main.dart';
import 'package:tu_tien_game/utils/lotties_assets.dart';
import 'package:lottie/lottie.dart';

class CultivationCharacterOverlay extends StatefulWidget {
  final String gender;
  final int level;
  final int stage;
  final int currentExp;
  final int maxExp;

  const CultivationCharacterOverlay({
    super.key,
    required this.gender,
    required this.level,
    required this.stage,
    required this.currentExp,
    required this.maxExp,
  });

  @override
  State<CultivationCharacterOverlay> createState() =>
      _CultivationCharacterOverlayState();
}

class _CultivationCharacterOverlayState
    extends State<CultivationCharacterOverlay> {
  late final ProgressBarGame _progressBarGame;
  late final GetPlatformGame _platformGame; // giữ 1 instance duy nhất

  @override
  void initState() {
    super.initState();

    // Progress bar game (giá trị ban đầu)
    _progressBarGame = ProgressBarGame(
      currentValue: widget.currentExp,
      maxValue: widget.maxExp,
    );

    // Nền “linh đài” — giữ cố định, không tạo lại mỗi build
    _platformGame = GetPlatformGame('linhdai6');
  }

  @override
  void didUpdateWidget(covariant CultivationCharacterOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Cập nhật thanh tiến trình nếu EXP thay đổi
    if (oldWidget.currentExp != widget.currentExp ||
        oldWidget.maxExp != widget.maxExp) {
      _progressBarGame.updateValues(widget.currentExp, widget.maxExp);
    }

    // (Tuỳ chọn) Nếu muốn đổi “linh đài” theo stage/level:
    // final newKey = _platformKeyFor(widget.stage);
    // _platformGame.showPlatform(newKey);
  }

  bool get canBreakthrough => widget.currentExp >= widget.maxExp;

  // (Tuỳ chọn) map stage -> key linh đài
  String _platformKeyFor(int stage) {
    final idx = (stage % 8);
    final n = idx == 0 ? 8 : idx;
    return 'linhdai$n';
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final screenWidth = screen.width;
    final screenHeight = screen.height;

    final overlayWidth = screenWidth * 0.85;
    final overlayHeight = screenWidth * 0.85;
    final platformSize = screenWidth * 2;
    final characterSize = screenWidth * 0.65;
    final buttonSize = screenWidth * 0.55;
    final sideButtonSize = screenWidth * 0.23;

    return Center(
      child: Transform.translate(
        offset: Offset(0, -screenHeight * 0.1),
        child: SizedBox(
          width: overlayWidth,
          height: overlayHeight * 1.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background Lottie (bọc RepaintBoundary để giới hạn vùng vẽ lại)
              RepaintBoundary(
                child: Lottie.asset(
                  LottieAssets.yellowCircle,
                  width: 300,
                  height: 300,
                ),
              ),
              RepaintBoundary(
                child: Lottie.asset(
                  LottieAssets.lighningCircle,
                  width: 200,
                  height: 200,
                ),
              ),

              // Vòng đất (linh đài)
              Positioned(
                bottom: -overlayHeight * 1.2,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: platformSize * 0.2,
                    height: platformSize + 200,
                    child: GameWidget(game: _platformGame),
                  ),
                ),
              ),

              // Nhân vật trung tâm
              CharacterMain(
                gender: widget.gender,
                level: widget.level,
                stage: widget.stage,
                characterSize: characterSize,
                bottomOffset: overlayHeight * 0.4,
              ),

              // Nút “Đột Phá”
              if (canBreakthrough)
                Positioned(
                  top: overlayHeight * 0.24,
                  child: GestureDetector(
                    onTap: () => debugPrint('⚡ Đột Phá'),
                    child: SizedBox(
                      width: buttonSize,
                      height: buttonSize * 0.9,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: RepaintBoundary(
                              child: Lottie.asset(
                                LottieAssets.dotPha,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(0, 40),
                            child: Text(
                              'Đột\nPhá',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: screenWidth * 0.07,
                                height: 0.93,
                                fontFamily: 'ThuPhapGiaoLong',
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                                decoration: TextDecoration.none,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(2, 2),
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Nút “Tâm Cảnh”
              Positioned(
                left: -15,
                top: overlayHeight * 0.6,
                child: GestureDetector(
                  onTap: () => debugPrint('🧘‍♂️ Tâm Cảnh'),
                  child: SizedBox(
                    width: sideButtonSize,
                    height: sideButtonSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RepaintBoundary(
                          child: Lottie.asset(
                            LottieAssets.tamCanh,
                            width: sideButtonSize,
                            height: sideButtonSize,
                          ),
                        ),
                        Text(
                          'Tâm\nCảnh',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth * 0.07,
                            height: 0.93,
                            fontFamily: 'ThuPhapGiaoLong',
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Image.asset(
                          'assets/images/xich.png',
                          width: sideButtonSize * 0.6,
                          height: sideButtonSize * 0.6,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Nút “Tâm Ma”
              Positioned(
                right: -15,
                top: overlayHeight * 0.6,
                child: GestureDetector(
                  onTap: () => debugPrint('🔥 Tâm Ma'),
                  child: SizedBox(
                    width: sideButtonSize,
                    height: sideButtonSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RepaintBoundary(
                          child: Lottie.asset(
                            LottieAssets.tamMa,
                            width: sideButtonSize,
                            height: sideButtonSize,
                          ),
                        ),
                        Text(
                          'Tâm\nMa',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth * 0.07,
                            height: 0.93,
                            fontFamily: 'ThuPhapGiaoLong',
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Image.asset(
                          'assets/images/xich.png',
                          width: sideButtonSize * 0.6,
                          height: sideButtonSize * 0.6,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Progress bar (Flame Game)
              Positioned(
                bottom: 0,
                left: screenWidth * 0.63,
                right: screenWidth * 0.5,
                child: SizedBox(
                  height: 40,
                  child: GameWidget(game: _progressBarGame),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================== ProgressBarGame (đã fix cập nhật) =====================
class ProgressBarGame extends FlameGame {
  int currentValue;
  int maxValue;
  _ProgressBar? _bar; // giữ ref đến component

  ProgressBarGame({required this.currentValue, required this.maxValue});

  @override
  Color backgroundColor() => Colors.transparent;

  void updateValues(int current, int max) {
    currentValue = current;
    maxValue = max;
    _bar?..updateValues(current, max); // đẩy vào component con
  }

  @override
  Future<void> onLoad() async {
    _bar = _ProgressBar(
      currentValue: currentValue,
      maxValue: maxValue,
      width: 150,
    );
    add(_bar!);
  }
}

class _ProgressBar extends PositionComponent with HasGameRef {
  int currentValue;
  int maxValue;
  final double width;

  _ProgressBar({
    required this.currentValue,
    required this.maxValue,
    required this.width,
  });

  void updateValues(int current, int max) {
    currentValue = current;
    maxValue = max;
  }

  double get progress =>
      maxValue > 0 ? (currentValue / maxValue).clamp(0, 1) : 0;

  @override
  Future<void> onLoad() async {
    size = Vector2(width, 20);
    anchor = Anchor.center;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final bgPaint = Paint()..color = Colors.white.withOpacity(0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2, -5, size.x, 10),
        const Radius.circular(5),
      ),
      bgPaint,
    );

    final fgPaint = Paint()..color = Colors.deepPurpleAccent;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2, -5, size.x * progress, 10),
        const Radius.circular(5),
      ),
      fgPaint,
    );

    final energyPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(-size.x / 2 + size.x * progress, 0),
        20,
        [Colors.purpleAccent, Colors.transparent],
      )
      ..blendMode = BlendMode.plus;
    canvas.drawCircle(
      Offset(-size.x / 2 + size.x * progress, 0),
      15,
      energyPaint,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '($currentValue / $maxValue)',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(offset: Offset(1, 1), color: Colors.black, blurRadius: 3),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x);

    tp.paint(canvas, Offset(-tp.width / 2 - 4, -20));
  }
}
