import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/screens/home/home_page_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_game.dart';

/// ✅ Ẩn nút back overlay khi có màn hình con (ThanhTichScreen) đang mở
class HuyenCanhOverlayScreen extends StatefulWidget {
  final String overlayKey;
  final HomePageScreen parentGame;
  final VoidCallback onClose; // callback để đóng overlay và quay về map

  const HuyenCanhOverlayScreen({
    super.key,
    required this.overlayKey,
    required this.parentGame,
    required this.onClose,
  });

  @override
  State<HuyenCanhOverlayScreen> createState() => _HuyenCanhOverlayScreenState();
}

class _HuyenCanhOverlayScreenState extends State<HuyenCanhOverlayScreen> {
  late HuyenCanhGame game;
  bool showBackButton = true;

  @override
  void initState() {
    super.initState();
    game = HuyenCanhGame();

    // 👂 Lắng nghe sự kiện từ game để ẩn/hiện nút back
    game.onMenuStateChanged = (hasActiveMenu) {
      setState(() {
        showBackButton = !hasActiveMenu; // Ẩn khi có menu con đang mở
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Game Flame hiển thị toàn màn
        Positioned.fill(child: GameWidget(game: game)),

        // Nút back để quay về MapPage - chỉ hiện khi không có menu con
        if (showBackButton)
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 10,
            left: 10,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // ✅ Đóng overlay và quay về MapPage
                  widget.onClose();
                },
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.cyan.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: IgnorePointer(
                      ignoring: true,
                      child: GameWidget<GetMiniIconGame>.controlled(
                        gameFactory: () => GetMiniIconGame("back"),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
