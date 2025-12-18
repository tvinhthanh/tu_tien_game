import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:tu_tien_game/components/items/get_island.dart';

class MapOverlay extends StatelessWidget {
  final VoidCallback onClose;
  final String? focusedIslandKey; // ✅ Island key cho GetIslandGame

  const MapOverlay({super.key, required this.onClose, this.focusedIslandKey});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ✅ Background overlay với GetIslandGame
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.blue.shade900.withOpacity(0.9),
                  Colors.purple.shade900.withOpacity(0.9),
                ],
              ),
            ),
            child: Stack(
              children: [
                // ✅ Main island hiển thị bằng GetIslandGame
                Center(
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(150),
                      border: Border.all(color: Colors.cyan.shade300, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(147),
                      child: GameWidget<GetIslandGame>.controlled(
                        gameFactory: () =>
                            GetIslandGame(focusedIslandKey ?? 'huyencanh'),
                      ),
                    ),
                  ),
                ),

                // ✅ Background islands nhỏ hơn
                Positioned(
                  top: 100,
                  left: 50,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(39),
                      child: Opacity(
                        opacity: 0.4,
                        child: GameWidget<GetIslandGame>.controlled(
                          gameFactory: () => GetIslandGame('vienhoa'),
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 150,
                  right: 80,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(29),
                      child: Opacity(
                        opacity: 0.4,
                        child: GameWidget<GetIslandGame>.controlled(
                          gameFactory: () => GetIslandGame('linhdiem'),
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 120,
                  left: 70,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(34),
                      child: Opacity(
                        opacity: 0.4,
                        child: GameWidget<GetIslandGame>.controlled(
                          gameFactory: () => GetIslandGame('kiemchi'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ✅ Island info hiển thị tên đảo hiện tại
        Positioned(
          top: 120,
          left: 30,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.cyan.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.redAccent, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Vị Trí Hiện Tại',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _getIslandDisplayName(focusedIslandKey ?? 'huyencanh'),
                  style: TextStyle(
                    color: Colors.cyan.shade300,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ✅ Island navigation panel
        Positioned(
          bottom: 100,
          left: 20,
          right: 20,
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  'assets/images/backgrounds/BGLinhDien.png',
                ), // Đường dẫn ảnh của bạn
                fit: BoxFit.cover, // Cách hiển thị ảnh
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.3), // Overlay tối để text dễ đọc
                  BlendMode.darken,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.map, color: Colors.amber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Khu Vực: ${_getIslandDisplayName(focusedIslandKey ?? 'huyencanh')}',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Khám phá các đảo huyền bí xung quanh',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ✅ Quick navigation buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickNavButton(
                      'Khám Phá',
                      Icons.explore,
                      Colors.green,
                    ),
                    _buildQuickNavButton(
                      'Bản Đồ',
                      Icons.map_outlined,
                      Colors.blue,
                    ),
                    _buildQuickNavButton(
                      'Teleport',
                      Icons.flash_on,
                      Colors.purple,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ✅ Close button
        Positioned(
          top: 30,
          right: 30,
          child: GestureDetector(
            onTap: onClose,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.cyan.withOpacity(0.5)),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
          ),
        ),

        // ✅ Floating particles effect
        ...List.generate(5, (index) {
          return Positioned(
            top: 200 + (index * 80.0),
            right: 20 + (index * 15.0),
            child: AnimatedContainer(
              duration: Duration(seconds: 2 + index),
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuickNavButton(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Helper để convert island key -> display name
  String _getIslandDisplayName(String islandKey) {
    switch (islandKey) {
      case 'vienhoa':
        return 'Viên Hoa Cảnh';
      case 'chudien':
        return 'Chủ Điện';
      case 'thuongdiem':
        return 'Thương Điếm';
      case 'huyencanh':
        return 'Huyễn Cảnh';
      case 'linhdiem':
        return 'Linh Điểm';
      case 'kiemchi':
        return 'Kiếm Trì';
      case 'haidao':
        return 'Hải Đảo';
      case 'dongphu':
        return 'Động Phủ';
      case 'thienvu':
        return 'Thiên Vũ';
      case 'bichau':
        return 'Bí Châu';
      case 'vanhoa':
        return 'Văn Hoa';
      case 'thanhky':
        return 'Thánh Kỳ';
      case 'baotho':
        return 'Bảo Tho';
      case 'kinhlong':
        return 'Kinh Long';
      case 'huyenmieu':
        return 'Huyền Miếu';
      case 'tiencanh':
        return 'Tiên Cảnh';
      case 'bachlong':
        return 'Bạch Long';
      case 'kimquang':
        return 'Kim Quang';
      case 'thiendia':
        return 'Thiên Địa';
      case 'huyenthien':
        return 'Huyền Thiên';
      case 'ngocnhan':
        return 'Ngọc Nhãn';
      case 'thanhtien':
        return 'Thánh Tiên';
      case 'kythuat':
        return 'Kỳ Thuật';
      case 'chienthan':
        return 'Chiến Thần';
      case 'bachu':
        return 'Ba Chu';
      case 'tieuthien':
        return 'Tiểu Thiên';
      case 'daithien':
        return 'Đại Thiên';
      case 'cuctien':
        return 'Cực Tiên';
      default:
        return 'Đảo Huyền Bí';
    }
  }
}
