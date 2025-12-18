import 'package:flutter/material.dart';
import 'package:tu_tien_game/screens/map/overplay/simple_overplay.dart';

class VienHoaOverlay extends StatelessWidget {
  final VoidCallback onClose;

  const VienHoaOverlay({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return SimpleOverlay(
      title: '💎 Linh Điểm',
      description: 'Nơi hấp thụ linh khí, tăng cường căn cơ và tu vi.',
      color: Colors.cyan,
      onClose: onClose,
    );
  }
}
