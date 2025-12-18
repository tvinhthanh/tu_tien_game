import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:tu_tien_game/utils/lotties_assets.dart';
import 'package:tu_tien_game/widgets/character/character_main.dart';

class CultivationOverlay extends StatelessWidget {
  const CultivationOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 330,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🌕 Các vòng linh khí
            Lottie.asset(LottieAssets.yellowCircle, width: 300, height: 300),
            Lottie.asset(LottieAssets.whiteCircle, width: 250, height: 250),
            Lottie.asset(LottieAssets.lighningCircle, width: 200, height: 200),

            // 🌍 Vòng đất
            Positioned(bottom: 0, child: Lottie.asset(LottieAssets.vongDat)),

            // 🧘‍♂️ Nhân vật trung tâm
            const CharacterMain(
              gender: 'male',
              level: 1,
              stage: 9,
              characterSize: 180,
              bottomOffset: 40,
            ),

            // // ⚡ Nút "Đột Phá"
            Positioned(
              top: 120,
              child: GestureDetector(
                onTap: () => debugPrint('⚡ Đột Phá'),
                child: SizedBox(
                  width: 220,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Lottie.asset(
                        LottieAssets.dotPha,
                        width: 220,
                        height: 200,
                      ),
                      const Text(
                        'Đột\nPhá',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          height: 26 / 28,
                          fontFamily: 'ThuPhapGiaoLong',
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          shadows: [
                            Shadow(offset: Offset(2, 2), color: Colors.black),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 💚 Tâm Cảnh
            Positioned(
              left: 0,
              top: 60,
              child: GestureDetector(
                onTap: () => debugPrint('🧘‍♂️ Tâm Cảnh'),
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Lottie.asset(LottieAssets.tamCanh, width: 90, height: 90),
                      const Text(
                        'Tâm\nCảnh',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          height: 26 / 28,
                          fontFamily: 'ThuPhapGiaoLong',
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      Image.asset(
                        'assets/images/xich.png',
                        width: 55,
                        height: 55,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ❤️‍🔥 Tâm Ma
            Positioned(
              right: 0,
              top: 60,
              child: GestureDetector(
                onTap: () => debugPrint('🔥 Tâm Ma'),
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Lottie.asset(LottieAssets.tamMa, width: 90, height: 90),
                      const Text(
                        'Tâm\nMa',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          height: 26 / 28,
                          fontFamily: 'ThuPhapGiaoLong',
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      Image.asset(
                        'assets/images/xich.png',
                        width: 55,
                        height: 55,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
