import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tu_tien_game/utils/lotties_assets.dart';

class AssetManager {
  static final AssetManager _instance = AssetManager._internal();
  factory AssetManager() => _instance;
  AssetManager._internal();

  bool _isInitialized = false;
  final Map<String, dynamic> _cachedAssets = {};

  // ✅ Images
  final List<String> _imagePaths = [
    'assets/images/characters/male_character.png',
    'assets/images/characters/female_character.png',
    'assets/images/backgrounds/home_bg.png',
    'assets/images/backgrounds/island_bg.png',
    'assets/images/items/xi_tuy_dan.png',
    'assets/images/ui/button_normal.png',
    'assets/images/ui/button_pressed.png',
  ];

  // ✅ Audio
  final List<String> _audioPaths = [
    'assets/audio/bgm/main_theme.mp3',
    'assets/audio/sfx/button_click.mp3',
    'assets/audio/sfx/level_up.mp3',
  ];

  // ✅ JSON config
  final List<String> _jsonPaths = [
    'assets/data/items.json',
    'assets/data/realms.json',
    'assets/data/quests.json',
  ];

  // ✅ Lottie JSON (thêm từ class LottieAssets)
  final List<String> _lottiePaths = [
    LottieAssets.splash,
    LottieAssets.enterButton,
    LottieAssets.loading,
    LottieAssets.data,
    LottieAssets.lighCircle,
    LottieAssets.tamCanh,
    LottieAssets.tamMa,
    LottieAssets.thanhKN,
    LottieAssets.whiteCircle,
    LottieAssets.yellowCircle,
    LottieAssets.lighningCircle,
    LottieAssets.vongDat,
    LottieAssets.dotPha,
  ];

  bool get isInitialized => _isInitialized;

  // ✅ Kiểm tra đã cache trước đó chưa
  Future<bool> checkIfFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('assets_cached') ?? false;
  }

  // ✅ Đánh dấu đã cache xong
  Future<void> markAssetsCached() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('assets_cached', true);
  }

  // ✅ Preload tất cả assets (thêm Lottie)
  Future<void> preloadAssets({
    required Function(double progress, String currentAsset) onProgress,
  }) async {
    if (_isInitialized) return;

    final totalAssets =
        _imagePaths.length +
        _audioPaths.length +
        _jsonPaths.length +
        _lottiePaths.length;
    int loadedAssets = 0;

    // Images → ByteData
    for (final path in _imagePaths) {
      try {
        final data = await rootBundle.load(path);
        _cachedAssets[path] = data; // ByteData
      } catch (e) {
        debugPrint('⚠️ Không thể load ảnh: $path - $e');
      } finally {
        loadedAssets++;
        onProgress(loadedAssets / totalAssets, path);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    // Audio → ByteData
    for (final path in _audioPaths) {
      try {
        final data = await rootBundle.load(path);
        _cachedAssets[path] = data; // ByteData
      } catch (e) {
        debugPrint('⚠️ Không thể load audio: $path - $e');
      } finally {
        loadedAssets++;
        onProgress(loadedAssets / totalAssets, path);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    // JSON config → String
    for (final path in _jsonPaths) {
      try {
        final data = await rootBundle.loadString(path);
        _cachedAssets[path] = data; // String
      } catch (e) {
        debugPrint('⚠️ Không thể load JSON: $path - $e');
      } finally {
        loadedAssets++;
        onProgress(loadedAssets / totalAssets, path);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    // 🟣 LOTTIE → String (JSON)
    for (final path in _lottiePaths) {
      try {
        final data = await rootBundle.loadString(path);
        _cachedAssets[path] = data; // String JSON
      } catch (e) {
        debugPrint('⚠️ Không thể load Lottie: $path - $e');
      } finally {
        loadedAssets++;
        onProgress(loadedAssets / totalAssets, path);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    _isInitialized = true;
    await markAssetsCached();
    debugPrint('✅ Đã preload ${_cachedAssets.length} assets (gồm Lottie)!');
  }

  // ✅ Precache images vào ImageCache của Flutter
  Future<void> precacheImages(BuildContext context) async {
    for (final path in _imagePaths) {
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        debugPrint('⚠️ Không thể precache: $path');
      }
    }
  }

  // ✅ Helper: lấy asset đã cache
  T? getCachedAsset<T>(String path) {
    final v = _cachedAssets[path];
    if (v is T) return v;
    return null;
  }

  // ✅ Lấy Lottie JSON dạng String
  String? getCachedLottieJson(String path) {
    final v = _cachedAssets[path];
    return v is String ? v : null;
  }

  // ✅ (Tuỳ chọn) Lấy Lottie JSON dạng Uint8List để dùng Lottie.memory(...)
  Uint8List? getCachedLottieBytes(String path) {
    final json = getCachedLottieJson(path);
    if (json == null) return null;
    return Uint8List.fromList(utf8.encode(json));
  }

  // ✅ Clear cache
  Future<void> clearCache() async {
    _cachedAssets.clear();
    _isInitialized = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('assets_cached');
  }
}
