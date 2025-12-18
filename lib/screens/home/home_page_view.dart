import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:tu_tien_game/widgets/character/full_assets_character_over_play.dart';
import 'package:tu_tien_game/screens/home/home_page_screen.dart';

class HomePageView extends StatefulWidget {
  const HomePageView({super.key});

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView> {
  late HomePageScreen _game;

  @override
  void initState() {
    super.initState();

    _game = HomePageScreen();

    // ✅ Gán callback cho SubBar trong game
    // _game.setupCallbacks(
    //   onLeftTap: () => debugPrint('🔥 Lịch luyện'),
    //   onRightTap: () => debugPrint('💎 Động phủ'),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),

          // 🌟 Overlay hiển thị phía dưới
          Align(
            alignment: Alignment.bottomCenter,
            child: CultivationCharacterOverlay(
              gender: 'male',
              level: 5,
              stage: 2,
              currentExp: 80,
              maxExp: 100,
            ),
          ),

          // 🎮 Game chính nằm trên cùng
        ],
      ),
    );
  }
}
