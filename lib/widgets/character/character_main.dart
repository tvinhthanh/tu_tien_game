import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/characters/character_assets.dart';

/// Widget hiển thị nhân vật chính giữa màn hình
class CharacterMain extends StatelessWidget {
  final String gender; // 'male' hoặc 'female'
  final int level; // 1–3
  final int stage; // tầng hiện tại, ví dụ: 9
  final double characterSize; // kích thước nhân vật
  final double bottomOffset; // khoảng cách lên từ đáy

  const CharacterMain({
    super.key,
    required this.gender,
    required this.level,
    required this.stage,
    this.characterSize = 260,
    this.bottomOffset = 120,
  });

  @override
  Widget build(BuildContext context) {
    // final bgImage = CharacterAssets.getBackgroundImage(level);
    final charImage = CharacterAssets.getCharacterImage(
      gender: gender,
      level: level,
    );
    final levelInfo = CultivationLevel.fromInt(level);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background tu tiên
        // Positioned.fill(
        //   child: Image.asset(
        //     bgImage,
        //     fit: BoxFit.cover,
        //   ),
        // ),

        // Nhân vật ngồi giữa
        Positioned(
          bottom: bottomOffset,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                charImage,
                height: characterSize,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 6),
              // Text(
              //   '${levelInfo.getFullNameWithStage(stage)}',
              //   style: const TextStyle(
              //     color: Colors.white,
              //     fontSize: 16,
              //     fontWeight: FontWeight.bold,
              //     shadows: [
              //       Shadow(
              //         color: Colors.black54,
              //         blurRadius: 4,
              //         offset: Offset(1, 1),
              //       )
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }
}

