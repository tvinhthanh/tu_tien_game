import 'package:flutter/material.dart';
import 'package:tu_tien_game/managers/asset_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  double _progress = 0.0;
  String _currentAsset = 'Đang khởi tạo...';
  bool _isFirstLaunch = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
    _checkAndLoadAssets();
  }

  Future<void> _checkAndLoadAssets() async {
    final assetManager = AssetManager();

    // ✅ Kiểm tra xem đã load lần nào chưa
    _isFirstLaunch = !(await assetManager.checkIfFirstLaunch());

    if (_isFirstLaunch) {
      // Lần đầu mở app - load tất cả
      await _loadAllAssets();
    } else {
      // Đã load rồi - chỉ cần delay ngắn
      await _quickStart();
    }
  }

  Future<void> _loadAllAssets() async {
    final assetManager = AssetManager();

    setState(() {
      _currentAsset = 'Đang tải tài nguyên game...';
    });

    // ✅ Preload tất cả assets
    await assetManager.preloadAssets(
      onProgress: (progress, asset) {
        setState(() {
          _progress = progress;
          _currentAsset = _getAssetName(asset);
        });
      },
    );

    // ✅ Precache images vào Flutter's ImageCache
    setState(() {
      _currentAsset = 'Đang tối ưu hóa hình ảnh...';
    });
    await assetManager.precacheImages(context);

    // ✅ Delay thêm để hiển thị 100%
    setState(() {
      _progress = 1.0;
      _currentAsset = 'Hoàn thành!';
    });
    await Future.delayed(const Duration(milliseconds: 500));

    _navigateToStart();
  }

  Future<void> _quickStart() async {
    // ✅ Đã cache rồi - vào game nhanh hơn
    setState(() {
      _currentAsset = 'Đang khởi động...';
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _progress = 1.0;
      _currentAsset = 'Chào mừng trở lại!';
    });

    await Future.delayed(const Duration(milliseconds: 500));
    _navigateToStart();
  }

  void _navigateToStart() {
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/start');
    }
  }

  String _getAssetName(String fullPath) {
    // Rút gọn tên file để hiển thị
    final parts = fullPath.split('/');
    if (parts.isEmpty) return fullPath;

    final fileName = parts.last;
    if (fileName.contains('character')) return 'Đang tải nhân vật...';
    if (fileName.contains('background')) return 'Đang tải bối cảnh...';
    if (fileName.contains('item')) return 'Đang tải vật phẩm...';
    if (fileName.contains('ui')) return 'Đang tải giao diện...';
    if (fileName.contains('.mp3') || fileName.contains('.wav')) {
      return 'Đang tải âm thanh...';
    }
    if (fileName.contains('.json')) return 'Đang tải dữ liệu...';

    return 'Đang tải $fileName...';
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black,
                Colors.deepPurple.shade900.withOpacity(0.3),
                Colors.black,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // ✅ Logo hoặc Title game
                  Text(
                    'Playouu',
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade300,
                      shadows: [
                        Shadow(color: Colors.amber.shade600, blurRadius: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tu Tiên Game',
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.amber.shade100,
                      letterSpacing: 2,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // ✅ Progress bar
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 8,
                            backgroundColor: Colors.grey.shade800,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.amber.shade400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ✅ Loading text
                        Text(
                          _currentAsset,
                          style: TextStyle(
                            color: Colors.amber.shade200,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // ✅ Progress percentage
                        Text(
                          '${(_progress * 100).toInt()}%',
                          style: TextStyle(
                            color: Colors.amber.shade100,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 2),

                  // ✅ Version info
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
