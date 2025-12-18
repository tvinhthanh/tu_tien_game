import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';

/// Một overlay đơn giản có tiêu đề, mô tả và nút đóng.
/// Dùng cho các overlay như Linh Điểm, Hải Đảo, Viên Hoa Cảnh, v.v.
///
/// Ví dụ dùng:
/// ```dart
/// return SimpleOverlay(
///   title: 'Linh Điểm',
///   description: 'Nơi tu luyện hấp thụ linh khí.',
///   color: Colors.cyan,
///   onClose: () => gameRef.overlays.remove('linhdiem_overlay'),
/// );
/// ```
class SimpleOverlay extends StatelessWidget {
  final String title;
  final String description;
  final Color color;
  final VoidCallback onClose;

  const SimpleOverlay({
    super.key,
    required this.title,
    required this.description,
    required this.color,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ✅ Lớp nền tối — chạm để đóng
        GestureDetector(
          onTap: onClose,
          child: Container(color: Colors.black),
        ),

        // ✅ Khung nội dung chính
        Center(
          child: Container(
            margin: const EdgeInsets.all(40),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: color.withOpacity(0.95),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🏷 Tiêu đề
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 2),
                        blurRadius: 8,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 📜 Mô tả
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 30),

                // 🧪 DEBUG: Thử cả 3 phương án để xem cái nào work
                Column(
                  children: [
                    // Phương án 1: GameWidget với debug info
                    _buildGameWidgetButton(),
                    const SizedBox(height: 10),

                    // Phương án 2: Material Icon (backup)
                    _buildBackupBackButton(),
                    const SizedBox(height: 10),

                    // Phương án 3: Custom image (nếu có file back.png)
                    _buildImageButton(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 🎮 Phương án 1: GameWidget (debug version)
  Widget _buildGameWidgetButton() {
    return GestureDetector(
      onTap: () {
        print("🎮 GameWidget button tapped!");
        onClose();
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.8),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.green, width: 2),
        ),
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: GameWidget<GetMiniIconGame>.controlled(
              gameFactory: () {
                print("🎮 Creating GetMiniIconGame for back icon");
                return GetMiniIconGame("back");
              },
            ),
          ),
        ),
      ),
    );
  }

  // 🔧 Phương án 2: Material Icon (luôn work)
  Widget _buildBackupBackButton() {
    return GestureDetector(
      onTap: () {
        print("🔧 Material Icon button tapped!");
        onClose();
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.red, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  // 🖼️ Phương án 3: Image.asset (nếu có file back.png)
  Widget _buildImageButton() {
    return GestureDetector(
      onTap: () {
        print("🖼️ Image button tapped!");
        onClose();
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.8),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.blue, width: 2),
        ),
        child: Center(
          child: Image.asset(
            'assets/images/icons/back.png', // Đường dẫn có thể khác
            width: 24,
            height: 24,
            color: Colors.white,
            errorBuilder: (context, error, stackTrace) {
              // Fallback nếu không tìm thấy file
              return const Icon(Icons.close, color: Colors.white, size: 24);
            },
          ),
        ),
      ),
    );
  }
}

/// ✅ Extension nhỏ để làm tối màu
extension ColorBrightness on Color {
  Color darken([double amount = 0.2]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}
