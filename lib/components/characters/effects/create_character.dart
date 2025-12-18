import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:rive/rive.dart' as rive;
import 'package:flame_rive/flame_rive.dart';
import 'package:collection/collection.dart';

/// Animation constants
class AnimationNames {
  static const List<String> intro = [
    "Nhanvat_In",
    "HoaSen_In",
    "LinhHon_In",
    "Background",
  ];
  static const List<String> idle = ["Nhanvat", "HoaSen", "LinhHon_Mid"];
  static const List<String> title = ["Title_In", "Title_Out"];
  static const List<String> femaleSelect = ["Nu_Click", "Nam_Out"];
  static const List<String> maleSelect = ["Nam_Click", "Nu_Out"];
}

/// Game configuration
class GameConfig {
  static const String riveFile = 'assets/rive/tutien-gop.riv';
  static const Duration introDuration = Duration(seconds: 3);
  static const double componentSizeNonFullscreen = 300.0;
  static const double componentVerticalPosition = 0.6;
  static const Color backgroundColor = Color(0xFF0B1020);
}

/// Game states
enum GameState { loading, intro, waitingForTitle, idle, interactive, error }

class CreateCharacter extends FlameGame with TapCallbacks {
  RiveComponent? _comp;
  final void Function(String gender)? onGenderSelected;
  final Duration bootDelay;

  CreateCharacter({
    this.onGenderSelected,
    this.bootDelay = const Duration(milliseconds: 3400),
  });
  late rive.RiveFile _riveFile;
  late List<rive.Artboard> _artboards = [];

  GameState _currentState = GameState.loading;
  int _artboardIndex = 0;
  bool fullScreenMode = true;

  final List<rive.RiveAnimationController> _activeControllers = [];

  @override
  Color backgroundColor() => GameConfig.backgroundColor;

  @override
  Future<void> onLoad() async {
    try {
      camera.viewfinder.anchor = Anchor.center;

      await _initializeRive();
      if (_artboards.isEmpty) {
        _setState(GameState.error);
        if (kDebugMode) debugPrint("❌ No artboards found in Rive file.");
        return;
      }

      _loadArtboard(0);

      // NEW: giữ trạng thái loading trong bootDelay
      _setState(GameState.loading);
      await Future.delayed(bootDelay);

      // Sau delay mới chạy intro
      _startIntroSequence();
    } catch (e, st) {
      if (kDebugMode) debugPrint("❌ Error loading game: $e\n$st");
      _setState(GameState.error);
    }
  }

  Future<void> _initializeRive() async {
    try {
      await rive.RiveFile.initialize();
      final bytes = await rootBundle.load(GameConfig.riveFile);
      _riveFile = rive.RiveFile.import(bytes);
      _artboards = _riveFile.artboards.toList();

      if (kDebugMode) {
        debugPrint("✅ Loaded ${_artboards.length} artboards");
        for (int i = 0; i < _artboards.length; i++) {
          debugPrint("  Artboard $i: ${_artboards[i].name}");
          // list animations per artboard to help mapping debug
          final names = _artboards[i].animations.map((a) => a.name).toList();
          debugPrint("    animations: ${names.join(', ')}");
        }
      }
    } catch (e, st) {
      if (kDebugMode) debugPrint("❌ Error initializing Rive: $e\n$st");
      rethrow;
    }
  }

  void _loadArtboard(int idx) {
    // protect: ensure artboards loaded and non-empty
    if (_artboards.isEmpty) {
      if (kDebugMode)
        debugPrint("❌ _loadArtboard called but no artboards available.");
      return;
    }

    // safe clamp: idx may be out-of-range; use math.min/max to avoid clamp error when bounds reversed
    final safeIdx = math.max(0, math.min(idx, _artboards.length - 1));

    // if same index already loaded, do nothing
    if (_comp != null && safeIdx == _artboardIndex) {
      if (kDebugMode)
        debugPrint(
          "ℹ️ Artboard $safeIdx already loaded, skipping _loadArtboard.",
        );
      return;
    }

    _cleanupCurrentComponent();

    _artboardIndex = safeIdx;
    final artboard = _artboards[_artboardIndex].instance();
    // advance once to initialize any internal state
    artboard.advance(0);

    _comp = RiveComponent(
      artboard: artboard,
      anchor: Anchor.center,
      size: _getComponentSize(),
      position: _getComponentPosition(),
    );

    add(_comp!);
    if (kDebugMode)
      debugPrint("✅ Loaded artboard $_artboardIndex: ${artboard.name}");
  }

  Vector2 _getComponentSize() => fullScreenMode
      ? size
      : Vector2.all(GameConfig.componentSizeNonFullscreen);
  Vector2 _getComponentPosition() => fullScreenMode
      ? size / 2
      : Vector2(size.x / 2, size.y * GameConfig.componentVerticalPosition);

  void _cleanupCurrentComponent() {
    if (_comp != null) {
      // remove controllers safely using a copy
      for (final c in List<rive.RiveAnimationController>.from(
        _activeControllers,
      )) {
        try {
          _comp!.artboard.removeController(c);
        } catch (_) {}
      }
      _activeControllers.clear();
      // remove component from game
      try {
        remove(_comp!);
      } catch (_) {}
      _comp = null;
    }
  }

  void _startIntroSequence() {
    _setState(GameState.intro);
    _playParallel(AnimationNames.intro, loop: false);

    Future.delayed(GameConfig.introDuration, () {
      if (_currentState == GameState.intro) {
        _setState(GameState.waitingForTitle);
        _playParallel(AnimationNames.idle, loop: true);
      }
    });
  }

  // ----------------------------
  // Helper: resolve animation name
  // ----------------------------
  /// Try to resolve desired animation name to an actual animation name on the artboard.
  /// Strategy: exact -> case-insensitive exact -> contains -> normalized -> fragment
  String? _findAnimName(rive.Artboard artboard, String desired) {
    final names = artboard.animations.map((a) => a.name).toList();
    if (names.isEmpty) return null;

    // exact
    if (names.contains(desired)) return desired;

    // case-insensitive exact
    final lower = desired.toLowerCase();
    final ciExact = names.firstWhereOrNull((n) => n.toLowerCase() == lower);
    if (ciExact != null) return ciExact;

    // contains (case-insensitive)
    final containsMatch = names.firstWhereOrNull(
      (n) => n.toLowerCase().contains(lower),
    );
    if (containsMatch != null) return containsMatch;

    // normalized (remove spaces/underscores) comparison
    String norm(String s) => s.replaceAll(RegExp(r'[\s_]+'), '').toLowerCase();
    final desiredNorm = norm(desired);
    final normMatch = names.firstWhereOrNull((n) => norm(n) == desiredNorm);
    if (normMatch != null) return normMatch;

    // fallback: first name that contains any keyword fragments from desired
    final parts = desired
        .split(RegExp(r'[_\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    for (final p in parts) {
      final frag = p.toLowerCase();
      final fragMatch = names.firstWhereOrNull(
        (n) => n.toLowerCase().contains(frag),
      );
      if (fragMatch != null) return fragMatch;
    }

    // nothing found
    return null;
  }

  /// Rive 0.13.x version: loop true → looping, false → oneshot
  void _playParallel(List<String> names, {bool loop = false}) {
    if (_comp == null) return;
    final artboard = _comp!.artboard;

    for (final desiredName in names) {
      try {
        final actualName = _findAnimName(artboard, desiredName);
        if (actualName == null) {
          if (kDebugMode)
            debugPrint(
              "❌ Animation '$desiredName' not found (no match on artboard ${artboard.name})",
            );
          continue;
        }

        if (loop) {
          final controller = rive.SimpleAnimation(actualName, autoplay: true);
          artboard.addController(controller);
          _activeControllers.add(controller);
          if (kDebugMode)
            debugPrint(
              "▶ Playing (loop): $actualName (requested: $desiredName)",
            );
        } else {
          // One-shot: when it finishes, try to add a hold animation named "<actualName>_Hold" or "<desiredName>_Hold"
          final controller = rive.OneShotAnimation(
            actualName,
            autoplay: true,
            onStop: () {
              try {
                final holdCandidates = [
                  '${actualName}',
                  '${desiredName}',
                  '${actualName}',
                  '${desiredName}',
                ];
                String? foundHold;
                for (final h in holdCandidates) {
                  final match = artboard.animations.firstWhereOrNull(
                    (a) => a.name == h,
                  );
                  if (match != null) {
                    foundHold = match.name;
                    break;
                  }
                }

                if (foundHold != null) {
                  final holdController = rive.SimpleAnimation(
                    foundHold,
                    autoplay: true,
                  );
                  artboard.addController(holdController);
                  _activeControllers.add(holdController);
                  if (kDebugMode)
                    debugPrint(
                      '🛑 OneShot finished — holding: $foundHold (requested: $desiredName)',
                    );
                } else {
                  if (kDebugMode)
                    debugPrint(
                      '🛑 OneShot finished for $actualName — no hold found for candidates: $holdCandidates',
                    );
                }
              } catch (e, st) {
                if (kDebugMode) debugPrint('Error in OneShot onStop: $e\n$st');
              }
            },
          );

          artboard.addController(controller);
          _activeControllers.add(controller);
          if (kDebugMode)
            debugPrint(
              "▶ Playing (oneshot): $actualName (requested: $desiredName)",
            );
        }
      } catch (e, st) {
        if (kDebugMode)
          debugPrint('⚠️ Failed to play animation $desiredName: $e\n$st');
      }
    }
  }

  void _setState(GameState newState) {
    if (_currentState != newState) {
      if (kDebugMode) debugPrint("🎮 State: $_currentState → $newState");
      _currentState = newState;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_comp == null) return;
    final pos = event.localPosition;

    switch (_currentState) {
      case GameState.waitingForTitle:
        _handleTitleTap();
        break;
      case GameState.interactive:
        _handleCharacterSelection(pos);
        break;
      case GameState.intro:
        _setState(GameState.waitingForTitle);
        _cleanupAnimations();
        _playParallel(AnimationNames.idle, loop: true);
        break;
      default:
        if (kDebugMode) debugPrint("🚫 Tap ignored in state: $_currentState");
    }
  }

  void _handleTitleTap() {
    _setState(GameState.interactive);
    _playParallel(AnimationNames.title, loop: false);
    if (kDebugMode) debugPrint("🎬 Title animation started");
  }

  void _handleCharacterSelection(Vector2 pos) {
    if (_comp == null) return;

    // Xóa animation select cũ
    for (final c in List<rive.RiveAnimationController>.from(
      _activeControllers,
    )) {
      String name = '';
      try {
        if (c is rive.SimpleAnimation)
          name = c.animationName;
        else if (c is rive.OneShotAnimation)
          name = (c as dynamic).animationName ?? '';
      } catch (_) {}
      if (AnimationNames.femaleSelect.contains(name) ||
          AnimationNames.maleSelect.contains(name)) {
        try {
          _comp!.artboard.removeController(c);
        } catch (_) {}
        _activeControllers.remove(c);
      }
    }

    final isFemale = pos.x < size.x / 2;
    final names = isFemale
        ? AnimationNames.femaleSelect
        : AnimationNames.maleSelect;

    _playParallel(names, loop: false);

    // Gọi callback về Flutter
    if (onGenderSelected != null) {
      onGenderSelected!(isFemale ? "female" : "male");
    }

    if (kDebugMode) {
      debugPrint(isFemale ? "👩 Female selected" : "👨 Male selected");
    }
  }

  void _cleanupAnimations() {
    if (_comp == null) return;
    for (final c in List<rive.RiveAnimationController>.from(
      _activeControllers,
    )) {
      try {
        _comp!.artboard.removeController(c);
      } catch (_) {}
    }
    _activeControllers.clear();
  }

  @override
  void onGameResize(Vector2 newSize) {
    super.onGameResize(newSize);
    if (_comp != null) {
      _comp!.position = _getComponentPosition();
      _comp!.size = _getComponentSize();
      if (kDebugMode) debugPrint("📐 Game resized to: $newSize");
    }
  }

  @override
  void onRemove() {
    _cleanupCurrentComponent();
    super.onRemove();
  }

  void toggleFullscreenMode() {
    fullScreenMode = !fullScreenMode;
    if (_comp != null) {
      _comp!.size = _getComponentSize();
      _comp!.position = _getComponentPosition();
    }
    if (kDebugMode) debugPrint("🖥️ Fullscreen: $fullScreenMode");
  }

  GameState get currentState => _currentState;
  int get artboardCount => _artboards.length;

  void switchArtboard(int index) {
    if (_artboards.isEmpty) {
      if (kDebugMode) debugPrint("⚠️ switchArtboard called but no artboards.");
      return;
    }
    if (index < 0 || index >= _artboards.length) {
      if (kDebugMode)
        debugPrint(
          "⚠️ switchArtboard index out of range: $index (allowed 0..${_artboards.length - 1})",
        );
      // clamp to valid range instead of throwing
      index = math.max(0, math.min(index, _artboards.length - 1));
    }
    if (index == _artboardIndex) {
      if (kDebugMode)
        debugPrint("ℹ️ switchArtboard: same index $index, ignoring.");
      return;
    }

    _loadArtboard(index);
    switch (_currentState) {
      case GameState.intro:
        _startIntroSequence();
        break;
      case GameState.waitingForTitle:
      case GameState.interactive:
        _playParallel(AnimationNames.idle, loop: true);
        break;
      default:
        break;
    }
  }

  void resetGame() {
    _cleanupAnimations();
    _startIntroSequence();
  }
}
