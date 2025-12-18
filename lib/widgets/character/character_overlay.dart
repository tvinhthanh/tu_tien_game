import 'package:flutter/material.dart';
import 'package:tu_tien_game/widgets/character/character_main.dart';

class CharacterOverlay extends StatelessWidget {
  final String gender;
  final int level;
  final int stage;

  const CharacterOverlay({
    super.key,
    required this.gender,
    required this.level,
    required this.stage,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.translate(
        offset: const Offset(0, -380), // 👈 chỉnh cao thấp: âm là lên, dương là xuống
        child: CharacterMain(
          gender: gender,
          level: level,
          stage: stage,
          characterSize: 220,
          bottomOffset: 0,
        ),
      ),
    );
  }
}
