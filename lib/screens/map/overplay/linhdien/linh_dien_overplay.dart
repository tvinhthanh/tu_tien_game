import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/screens/home/home_page_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/linhdien/linh_dien_game.dart';

class LinhDiemOverlay extends StatelessWidget {
  final VoidCallback onClose;
  const LinhDiemOverlay({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GameWidget(game: LinhDienGame()),

        // 🔙 Nút quay lại
        Positioned(
          bottom: 20,
          left: 20,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 30,
            ),
            onPressed: onClose,
          ),
        ),
      ],
    );
  }
}

/// ✅ Widget Flutter chứa FlameGame con
class LinhDienOverlayScreen extends StatelessWidget {
  final String overlayKey;
  final HomePageScreen parentGame;

  const LinhDienOverlayScreen({
    super.key,
    required this.overlayKey,
    required this.parentGame, required bool Function() onClose,
  });

  @override
  Widget build(BuildContext context) {
    final game = LinhDienGame();

    return Stack(
      children: [
        GameWidget(game: game),
        Positioned(
          bottom: 20,
          left: 20,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              // ✅ Gọi trực tiếp parentGame để tắt overlay
              parentGame.overlays.remove(overlayKey);
            },
          ),
        ),
      ],
    );
  }
}
