import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart' show Vector2;
import 'package:tu_tien_game/components/items/get_island.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';

class MapPage extends StatefulWidget {
  final Function(String overlayName)? onAddOverlay;

  const MapPage({super.key, this.onAddOverlay});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with SingleTickerProviderStateMixin {
  late AnimationController _floatingController;

  String _stackWords(String s) {
    final words = s.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.join('\n'); // "Viên\nHoa\nCảnh"
  }

  final TransformationController _transformationController =
      TransformationController();
  double _currentScale = 2.0;

  // ✅ Islands với size tùy chỉnh
  final List<IslandData> islands = [
    IslandData(
      id: 'vien_hoa',
      name: 'Viên Hoa Cảnh',
      center: const Offset(0.25, 0.25),
      width: 180.0,
      height: 150.0,
      description: 'Khu vườn hoa xinh đẹp',
      overlayName: 'vienhoa_overlay',
      islandKey: 'vuonhoa',
    ),
    IslandData(
      id: 'chu_dien',
      name: 'Chủ Điện',
      center: const Offset(0.65, 0.15),
      width: 300.0,
      height: 230.0,
      description: 'Điện thờ chính',
      overlayName: 'chudien_overlay',
      islandKey: 'chuaden',
    ),
    IslandData(
      id: 'thuong_diem',
      name: '',
      center: const Offset(0.7, 0.4),
      width: 150.0,
      height: 120.0,
      description: 'Khu chợ giao dịch',
      overlayName: 'thuongdiem_overlay',
      islandKey: 'duongxanh',
    ),
    IslandData(
      id: 'huyen_canh',
      name: 'Huyễn Cảnh',
      center: const Offset(0.7, 0.57),
      width: 300.0,
      height: 230.0,
      description: 'Huyễn cảnh thần bí',
      overlayName: 'huyencanh_overlay',
      islandKey: 'kiemtim',
    ),
    IslandData(
      id: 'linh_diem',
      name: 'Hồ Tre',
      center: const Offset(0.27, 0.63),
      width: 200.0,
      height: 170.0,
      description: 'Hồ sen thiêng',
      overlayName: 'linhdiem_overlay',
      islandKey: 'hotre',
    ),
    IslandData(
      id: 'kiem_chi',
      name: 'Kiếm Trì',
      center: const Offset(0.25, 0.83),
      width: 280.0,
      height: 200.0,
      description: 'Nơi luyện kiếm',
      overlayName: 'kiemchi_overlay',
      islandKey: 'kiemlinh',
    ),
    IslandData(
      id: 'huyen_mon',
      name: 'Huyễn Môn',
      center: const Offset(0.75, 0.80),
      width: 300.0,
      height: 230.0,
      description: 'Đảo giữa biển khơi',
      overlayName: 'huyenmon_overlay',
      islandKey: 'rungxanh',
    ),
    IslandData(
      id: 'bai_linh',
      name: 'Bài Linh',
      center: const Offset(0.3, 0.482),
      width: 300.0,
      height: 200.0,
      description: 'Trao đổi linh bài',
      overlayName: 'bailinh_overlay',
      islandKey: 'nongrang',
    ),
    IslandData(
      id: 'cay_nho',
      name: '',
      center: const Offset(0.3, 0.1),
      width: 220.0,
      height: 110.0,
      description: 'Cây nhỏ',
      overlayName: 'caynho_overlay',
      islandKey: 'rungthac',
    ),
  ];

  IslandData? selectedIsland;
  Offset? tapPosition;

  @override
  void initState() {
    super.initState();
    _enableFullscreen();

    // Animation controller cho các đảo bay
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  void _enableFullscreen() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  IslandData? _getIslandAtPosition(Offset localPosition, Size screenSize) {
    if (screenSize.width <= 0 || screenSize.height <= 0) return null;

    final relativeX = localPosition.dx / screenSize.width;
    final relativeY = localPosition.dy / screenSize.height;
    final tapPoint = Offset(relativeX, relativeY);

    for (final island in islands) {
      final halfWidthRatio = (island.width / 2.0) / screenSize.width;
      final halfHeightRatio = (island.height / 2.0) / screenSize.height;

      final islandLeft = island.center.dx - halfWidthRatio;
      final islandRight = island.center.dx + halfWidthRatio;
      final islandTop = island.center.dy - halfHeightRatio;
      final islandBottom = island.center.dy + halfHeightRatio;

      if (tapPoint.dx >= islandLeft &&
          tapPoint.dx <= islandRight &&
          tapPoint.dy >= islandTop &&
          tapPoint.dy <= islandBottom) {
        return island;
      }
    }
    return null;
  }

  void _handleTap(TapDownDetails details, Size sceneSize) {
    // 1) Tọa độ trong GestureDetector
    Offset p = details.localPosition;

    // 2) Quy về tọa độ "scene" của InteractiveViewer (loại bỏ scale/pan)
    p = _transformationController.toScene(p);

    // ❌ BỎ: Không cần trừ floating animation nữa vì mỗi đảo bay riêng

    setState(() {
      tapPosition = p; // nếu cần highlight vị trí
      selectedIsland = _getIslandAtPosition(p, sceneSize);
    });

    if (selectedIsland != null) {
      _showIslandInfo(selectedIsland!);
    }
  }

  void _showIslandInfo(IslandData island) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        final maxH = size.height * 0.75; // giới hạn tối đa 75% chiều cao màn
        final double previewW = (island.width * 1.2).clamp(120.0, 240.0);
        final double previewH = (island.height * 1.2).clamp(100.0, 180.0);

        return SafeArea(
          child: Container(
            constraints: BoxConstraints(maxHeight: maxH),
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.purple.shade900.withOpacity(0.95),
                  Colors.blue.shade900.withOpacity(0.95),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              border: Border.all(color: Colors.cyan.shade300, width: 2),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: 24 + MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // co theo nội dung
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // drag handle
                  Container(
                    width: 50,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // ✅ Preview (kích thước co giãn, không đẩy tràn)
                  SizedBox(
                    width: previewW,
                    height: previewH,
                    child: GameWidget<GetIslandGame>.controlled(
                      gameFactory: () => GetIslandGame(
                        island.islandKey,
                        Vector2(previewW, previewH),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tiêu đề
                  Text(
                    island.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 2),
                          blurRadius: 4,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Kích thước
                  Text(
                    '${island.width.toInt()} x ${island.height.toInt()}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.cyan.shade300,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Mô tả (wrap text)
                  Text(
                    island.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Nút
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // đóng sheet
                        _navigateToIsland(island); // đi tới đảo
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.flight_takeoff, size: 24),
                          SizedBox(width: 10),
                          Text(
                            'Đến Đảo',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToIsland(IslandData island) {
    debugPrint(
      '🏝️ Navigating to ${island.name} - Overlay: ${island.overlayName}',
    );
    Navigator.pop(context);

    if (widget.onAddOverlay != null) {
      widget.onAddOverlay?.call(island.overlayName);
      debugPrint('✅ Added overlay: ${island.overlayName}');
    } else {
      debugPrint('⚠️ onAddOverlay callback is null!');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Callback không được setup cho ${island.name}'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background gradient (giữ lại dưới cùng)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue.shade900, Colors.purple.shade900],
              ),
            ),
          ),

          // ✅ Main map background
          InteractiveViewer(
            transformationController: _transformationController,
            minScale: 0.5,
            maxScale: 3.0,
            constrained: false,
            onInteractionUpdate: (details) {
              setState(() {
                _currentScale = _transformationController.value
                    .getMaxScaleOnAxis();
              });
            },
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final Size scr = MediaQuery.of(context).size;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) => _handleTap(details, scr),
                    child: Stack(
                      children: [
                        // ✅ Background map image (không bay)
                        Container(
                          width: scr.width,
                          height: scr.height,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                'assets/images/backgrounds/BGLinhDien.png',
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),

                        // ✅ Islands (MỖI ĐẢO bay riêng với delay khác nhau)
                        ...islands.asMap().entries.map((entry) {
                          final int index = entry.key;
                          final IslandData island = entry.value;

                          // Tạo animation riêng cho mỗi đảo với delay khác nhau
                          final Animation<double> islandFloat =
                              Tween<double>(
                                begin: 0,
                                end: 8, // Bay 8 pixel
                              ).animate(
                                CurvedAnimation(
                                  parent: _floatingController,
                                  curve: Interval(
                                    (index * 0.1) % 1.0, // Delay khác nhau
                                    1.0,
                                    curve: Curves.easeInOut,
                                  ),
                                ),
                              );

                          final double leftPos =
                              (island.center.dx * scr.width) -
                              (island.width / 2);
                          final double topPos =
                              (island.center.dy * scr.height) -
                              (island.height / 2);

                          return AnimatedBuilder(
                            animation: islandFloat,
                            builder: (context, child) {
                              return Positioned(
                                left: leftPos,
                                top:
                                    topPos +
                                    islandFloat
                                        .value, // 👈 Bay theo animation riêng
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    SizedBox(
                                      width: island.width,
                                      height: island.height,
                                      child:
                                          GameWidget<GetIslandGame>.controlled(
                                            gameFactory: () =>
                                                GetIslandGame(island.islandKey),
                                          ),
                                    ),
                                    if (selectedIsland?.id == island.id)
                                      Positioned(
                                        top: -5,
                                        right: -5,
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: Colors.amber,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.amber.withOpacity(
                                                  0.6,
                                                ),
                                                blurRadius: 10,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.location_on,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          );
                        }).toList(),

                        // ✅ Island labels: bay cùng với đảo
                        ...islands
                            .asMap()
                            .entries
                            .where((e) => e.value.name.trim().isNotEmpty)
                            .map((entry) {
                              final int index = entry.key;
                              final IslandData island = entry.value;

                              // Animation giống với đảo tương ứng
                              final Animation<double> islandFloat =
                                  Tween<double>(begin: 0, end: 8).animate(
                                    CurvedAnimation(
                                      parent: _floatingController,
                                      curve: Interval(
                                        (index * 0.1) % 1.0,
                                        1.0,
                                        curve: Curves.easeInOut,
                                      ),
                                    ),
                                  );

                              final Size scr = MediaQuery.of(context).size;

                              // Chuỗi theo TỪ (VD: "Viên\nHoa\nCảnh")
                              final String stackedName = _stackWords(
                                island.name,
                              );

                              // Kích thước + font
                              final double boardW = 64; // bảng cơ bản
                              final double fontSize = (scr.width * 0.02).clamp(
                                12.0,
                                26.0,
                              );
                              final int lineCount = stackedName
                                  .split('\n')
                                  .length;
                              final double estHeight =
                                  (lineCount * fontSize * 1.02) + 16;
                              final double boardH = estHeight.clamp(
                                80.0,
                                240.0,
                              );

                              // Vị trí (ở giữa đảo)
                              final double centerX =
                                  island.center.dx * scr.width;
                              final double centerY =
                                  island.center.dy * scr.height;

                              double leftPos = centerX - (boardW / 2) - 60;
                              double topPos =
                                  centerY - (boardH / 2) - 8; // hơi lệch lên tí

                              leftPos = leftPos.clamp(0.0, scr.width - boardW);
                              topPos = topPos.clamp(0.0, scr.height - boardH);

                              // 🎚 Tỷ lệ thu nhỏ nền
                              const double bgScale = 0.6;

                              return AnimatedBuilder(
                                animation: islandFloat,
                                builder: (context, child) {
                                  return Positioned(
                                    left: leftPos,
                                    top:
                                        topPos +
                                        islandFloat.value, // 👈 Bay cùng đảo
                                    child: SizedBox(
                                      width: boardW,
                                      height: boardH,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // 🖼️ Nền bảng nhỏ hơn chữ
                                          Transform.scale(
                                            scale: bgScale,
                                            child: Image.asset(
                                              'assets/images/backgrounds/DiaDanh.png',
                                              width: boardW,
                                              height: boardH,
                                              fit: BoxFit.fill,
                                            ),
                                          ),

                                          // ✍️ Chữ theo TỪ (viền + fill)
                                          Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Text(
                                                stackedName,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: fontSize,
                                                  height: 1.02,
                                                  fontFamily: 'ThuPhapGiaoLong',
                                                  fontWeight: FontWeight.w400,
                                                  decoration:
                                                      TextDecoration.none,
                                                  foreground: Paint()
                                                    ..style =
                                                        PaintingStyle.stroke
                                                    ..strokeWidth = 3
                                                    ..color = Colors.black,
                                                ),
                                              ),
                                              Text(
                                                stackedName,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: fontSize,
                                                  height: 1.02,
                                                  fontFamily: 'ThuPhapGiaoLong',
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            })
                            .toList(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Back button với mini icon
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 10,
            left: 10,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  _enableFullscreen();
                  Navigator.pop(context);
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
                    child: GameWidget<GetMiniIconGame>.controlled(
                      gameFactory: () => GetMiniIconGame("back"),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ IslandData model với width và height
class IslandData {
  final String id;
  final String name;
  final Offset center;
  final double width;
  final double height;
  final String description;
  final String overlayName;
  final String islandKey;

  IslandData({
    required this.id,
    required this.name,
    required this.center,
    required this.width,
    required this.height,
    required this.description,
    required this.overlayName,
    required this.islandKey,
  });
}
