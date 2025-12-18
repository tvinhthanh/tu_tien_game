import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tu_tien_game/components/characters/info/character_process_log.dart';
import 'package:tu_tien_game/screens/character/create_character_screen.dart';
import 'package:tu_tien_game/screens/home/home_page_screen.dart';
import 'package:tu_tien_game/screens/home/home_page_view.dart';
import 'package:tu_tien_game/screens/map/map.dart';
import 'package:tu_tien_game/screens/map/map_overlay.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_overplay.dart';
import 'package:tu_tien_game/screens/map/overplay/linhdien/linh_dien_game.dart'; // ✅ dùng game chứ không dùng overlay
import 'package:tu_tien_game/screens/map/overplay/linhdien/linh_dien_overplay.dart';
import 'package:tu_tien_game/screens/splash/splash_screen.dart';
import 'package:tu_tien_game/screens/start_screen.dart';
import 'package:tu_tien_game/widgets/character/character_overlay.dart';
import 'package:tu_tien_game/widgets/character/full_assets_character_over_play.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Ẩn thanh trạng thái & thanh điều hướng
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [],
  );

  // ✅ Chỉ cho phép xoay dọc
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tu Tiên Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/start': (context) => const StartScreen(),
        '/create-character': (context) => const CreateCharacterScreen(),
        '/homepage2': (context) => const HomePageView(),
        '/homepage': (context) => const HomePageWrapper(),
      },
    );
  }
}

class HomePageWrapper extends StatefulWidget {
  const HomePageWrapper({super.key});

  @override
  State<HomePageWrapper> createState() => _HomePageWrapperState();
}

class _HomePageWrapperState extends State<HomePageWrapper>
    with WidgetsBindingObserver {
  late HomePageScreen _game;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _game = HomePageScreen();
    WidgetsBinding.instance.addObserver(this);
    _enableFullscreen();
    _setupNavigationCallback();
  }

  void _enableFullscreen() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _enableFullscreen();
    }
  }

  void _setupNavigationCallback() {
    _game.onNavigate = (route) {
      if (_isNavigating) {
        debugPrint('⚠️ Already navigating, skipping...');
        return;
      }

      _isNavigating = true;
      debugPrint('🚀 Navigating to: $route');

      if (route == '/map') {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => MapPage(
                  onAddOverlay: (overlayName) {
                    debugPrint('🧩 onAddOverlay called with: $overlayName');
                    _game.overlays.add(overlayName);
                  },
                ),
              ),
            )
            .then((_) {
              _resetAfterPop();
            });
      } else {
        Navigator.of(
          context,
        ).pushNamed(route).then((_) => _resetAfterPop()).catchError((error) {
          debugPrint('❌ Navigation error: $error');
          _isNavigating = false;
        });
      }
    };
  }

  void _resetAfterPop() {
    debugPrint('🏠 Returned to HomePage');
    _isNavigating = false;
    _enableFullscreen();
    if (mounted) {
      _game.addLog('🏠 Đã trở về Linh Điện...', LogType.normal);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Thoát game?'),
            content: const Text('Bạn có chắc muốn thoát khỏi game?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Thoát'),
              ),
            ],
          ),
        );
        if (shouldPop == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          child: GameWidget(
            game: _game,
            overlayBuilderMap: {
              // 👤 Overlay nhân vật
              'characterOverlay': (ctx, game) =>
                  const CharacterOverlay(gender: 'male', level: 1, stage: 9),

              // 🌌 Overlay tu luyện chính
              'cultivationCharacterOverlay': (ctx, game) =>
                  const CultivationCharacterOverlay(
                    currentExp: 8788,
                    maxExp: 68788,
                    gender: 'male',
                    level: 1,
                    stage: 9,
                  ),

              // 🗺️ Overlay bản đồ
              'MapOverlay': (ctx, game) => MapOverlay(
                onClose: () =>
                    (game as HomePageScreen).overlays.remove('MapOverlay'),
              ),

              // 💎 Linh Điện (FlameGame riêng)
              'linhdiem_overlay': (ctx, game) => LinhDienOverlayScreen(
                overlayKey: 'linhdiem_overlay',
                parentGame: game as HomePageScreen,
                onClose: () => (game as HomePageScreen).overlays.remove(
                  'linhdiem_overlay',
                ),
              ),
              // 💎 Huyễn Cảnh (FlameGame riêng)
              'huyencanh_overlay': (ctx, game) => HuyenCanhOverlayScreen(
                overlayKey: 'huyencanh_overlay',
                parentGame: game as HomePageScreen,
                onClose: () => (game as HomePageScreen).overlays.remove(
                  'huyencanh_overlay',
                ),
              ),
            },
            initialActiveOverlays: const ['cultivationCharacterOverlay'],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game.onNavigate = null;
    super.dispose();
  }
}
