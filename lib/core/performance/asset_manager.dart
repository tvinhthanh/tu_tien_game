import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

/// Centralized asset management for better performance
class AssetManager {
  static final AssetManager _instance = AssetManager._internal();
  factory AssetManager() => _instance;
  AssetManager._internal();

  final Map<String, ui.Image> _imageCache = {};
  final Map<String, Sprite> _spriteCache = {};
  final Map<String, SpriteAnimation> _animationCache = {};

  /// Preload critical assets
  Future<void> preloadCriticalAssets(Images images) async {
    debugPrint('🎨 Preloading critical assets...');

    final criticalAssets = [
      'backgrounds/BGLinhDien.png',
      'backgrounds/NenChat.png',
      'backgrounds/NenIcon.png',
      'images/ui/KhungAvatar.png',
      'images/ui/KhungAvatar2.png',
    ];

    for (final asset in criticalAssets) {
      try {
        await _loadAndCacheImage(images, asset);
        debugPrint('✅ Loaded: $asset');
      } catch (e) {
        debugPrint('❌ Failed to load: $asset - $e');
      }
    }

    debugPrint('🎨 Critical assets preloading completed');
  }

  /// Load and cache image with memory management
  Future<ui.Image> _loadAndCacheImage(Images images, String assetPath) async {
    if (_imageCache.containsKey(assetPath)) {
      return _imageCache[assetPath]!;
    }

    final image = await images.load(assetPath);
    _imageCache[assetPath] = image;
    return image;
  }

  /// Get cached sprite or load if not cached
  Future<Sprite> getSprite(Images images, String assetPath) async {
    if (_spriteCache.containsKey(assetPath)) {
      return _spriteCache[assetPath]!;
    }

    final image = await _loadAndCacheImage(images, assetPath);
    final sprite = Sprite(image);
    _spriteCache[assetPath] = sprite;
    return sprite;
  }

  /// Load character sprites with optimization
  Future<List<Sprite>> loadCharacterSprites(
    Images images,
    String gender,
  ) async {
    final sprites = <Sprite>[];

    for (int i = 0; i < 5; i++) {
      final assetPath = 'characters/$i-$gender.png';
      try {
        final sprite = await getSprite(images, assetPath);
        sprites.add(sprite);
      } catch (e) {
        debugPrint('❌ Failed to load character sprite: $assetPath');
      }
    }

    return sprites;
  }

  /// Load background sprites
  Future<List<Sprite>> loadBackgroundSprites(Images images) async {
    final backgrounds = <Sprite>[];

    for (int i = 1; i <= 6; i++) {
      final assetPath = 'backgrounds/bg-game-$i.png';
      try {
        final sprite = await getSprite(images, assetPath);
        backgrounds.add(sprite);
      } catch (e) {
        debugPrint('❌ Failed to load background: $assetPath');
      }
    }

    return backgrounds;
  }

  /// Clear cache when memory is low
  void clearCache() {
    debugPrint('🧹 Clearing asset cache...');
    _imageCache.clear();
    _spriteCache.clear();
    _animationCache.clear();
  }

  /// Get cache statistics
  Map<String, int> getCacheStats() {
    return {
      'images': _imageCache.length,
      'sprites': _spriteCache.length,
      'animations': _animationCache.length,
    };
  }

  /// Memory-efficient sprite component creation
  SpriteComponent createOptimizedSpriteComponent({
    required String assetPath,
    required Images images,
    Vector2? size,
    Vector2? position,
    Anchor anchor = Anchor.center,
  }) {
    return SpriteComponent.fromImage(
      _loadAndCacheImage(images, assetPath).then((image) => image) as ui.Image,
      size: size,
      position: position,
      anchor: anchor,
    );
  }
}

/// Performance monitoring utilities
class PerformanceMonitor {
  static final Map<String, Duration> _operationTimes = {};

  /// Track operation performance
  static Future<T> trackOperation<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    final stopwatch = Stopwatch()..start();

    try {
      final result = await operation();
      stopwatch.stop();

      _operationTimes[operationName] = stopwatch.elapsed;
      debugPrint('⏱️ $operationName took ${stopwatch.elapsedMilliseconds}ms');

      return result;
    } catch (e) {
      stopwatch.stop();
      debugPrint(
        '❌ $operationName failed after ${stopwatch.elapsedMilliseconds}ms: $e',
      );
      rethrow;
    }
  }

  /// Track sync operation performance
  static T trackSyncOperation<T>(String operationName, T Function() operation) {
    final stopwatch = Stopwatch()..start();

    try {
      final result = operation();
      stopwatch.stop();

      _operationTimes[operationName] = stopwatch.elapsed;
      debugPrint('⏱️ $operationName took ${stopwatch.elapsedMilliseconds}ms');

      return result;
    } catch (e) {
      stopwatch.stop();
      debugPrint(
        '❌ $operationName failed after ${stopwatch.elapsedMilliseconds}ms: $e',
      );
      rethrow;
    }
  }

  /// Get performance statistics
  static Map<String, Duration> getPerformanceStats() {
    return Map.unmodifiable(_operationTimes);
  }

  /// Clear performance tracking
  static void clearStats() {
    _operationTimes.clear();
  }
}
