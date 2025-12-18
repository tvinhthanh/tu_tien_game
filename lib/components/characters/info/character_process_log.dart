import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

enum LogType {
  normal, // Trắng
  success, // Xanh lá
  warning, // Vàng
  error, // Đỏ
  special, // Vàng gold
}

class LogMessage {
  final String message;
  final LogType type;
  final DateTime timestamp;

  LogMessage({
    required this.message,
    this.type = LogType.normal,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class LogChatComponent extends PositionComponent with HasGameRef {
  final double chatHeight;
  final int maxLogs;
  final List<LogMessage> _logs = [];

  ui.Image? _backgroundImage;
  SpriteComponent? _background;
  double _scrollOffset = 0;
  final double _lineHeight = 16;

  LogChatComponent({this.chatHeight = 150, this.maxLogs = 50})
    : super(anchor: Anchor.bottomLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Load background
    await _loadBackground();

    // Thêm log mặc định
    addLog('Bắt đầu tu luyện...', LogType.special);
  }

  Future<void> _loadBackground() async {
    try {
      _backgroundImage = await game.images.load('backgrounds/NenChat.png');
      _background = SpriteComponent(
        sprite: Sprite(_backgroundImage!),
        size: Vector2(game.size.x, chatHeight),
        position: Vector2.zero(),
        anchor: Anchor.topLeft,
        priority: -1,
      );
      add(_background!);
    } catch (e) {
      debugPrint('Error loading log chat background: $e');
    }
  }

  /// Thêm log mới
  void addLog(String message, [LogType type = LogType.normal]) {
    _logs.add(LogMessage(message: message, type: type));

    // Giới hạn số lượng log
    if (_logs.length > maxLogs) {
      _logs.removeAt(0);
    }

    // Auto scroll xuống cuối
    _scrollOffset = (_logs.length * _lineHeight - chatHeight + 30).clamp(
      0,
      double.infinity,
    );
  }

  /// Xóa tất cả log
  void clearLogs() {
    _logs.clear();
    _scrollOffset = 0;
  }

  Color _getColorForType(LogType type) {
    switch (type) {
      case LogType.success:
        return Colors.lightGreenAccent;
      case LogType.warning:
        return Colors.amber;
      case LogType.error:
        return Colors.redAccent;
      case LogType.special:
        return Colors.yellowAccent;
      case LogType.normal:
      default:
        return Colors.white;
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, chatHeight),
      Paint()..color = Colors.black.withOpacity(0.8),
    );
    super.render(canvas);

    if (_logs.isEmpty) {
      // Hiển thị text "Chưa có log"
      final tp = TextPainter(
        text: const TextSpan(
          text: 'Chưa có log tu luyện',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.x);

      tp.paint(
        canvas,
        Offset((size.x - tp.width) / 2, (chatHeight - tp.height) / 2),
      );
      return;
    }

    // Vẽ các dòng log
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.x, chatHeight));

    double currentY = 10 - _scrollOffset;

    for (final log in _logs) {
      if (currentY > chatHeight) break;
      if (currentY + _lineHeight < 0) {
        currentY += _lineHeight;
        continue;
      }

      final tp = TextPainter(
        text: TextSpan(
          text: log.message,
          style: TextStyle(
            color: _getColorForType(log.type),
            fontSize: 12,
            fontWeight: log.type == LogType.special
                ? FontWeight.bold
                : FontWeight.normal,
            shadows: const [
              Shadow(offset: Offset(1, 1), color: Colors.black, blurRadius: 3),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 3,
      )..layout(maxWidth: size.x - 20);

      tp.paint(canvas, Offset(10, currentY));
      currentY += tp.height + 4;
    }

    canvas.restore();
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    size = Vector2(canvasSize.x, chatHeight);
    position = Vector2(0, canvasSize.y);
    _background?.size = Vector2(canvasSize.x, chatHeight);
  }
}
