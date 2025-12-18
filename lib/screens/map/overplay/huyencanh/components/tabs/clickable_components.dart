import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

/// Click area hình tròn
class ClickableCircleArea extends CircleComponent with TapCallbacks {
  final VoidCallback onTap;

  ClickableCircleArea({
    required this.onTap,
    required double radius,
    required Vector2 position,
  }) : super(
         radius: radius,
         position: position,
         paint: Paint()..color = Colors.transparent,
       );

  @override
  bool onTapDown(TapDownEvent event) {
    onTap();
    return true;
  }
}

/// Click area hình chữ nhật
class ClickableRectArea extends RectangleComponent with TapCallbacks {
  final VoidCallback onTap;

  ClickableRectArea({
    required this.onTap,
    required Vector2 size,
    required Vector2 position,
  }) : super(
         size: size,
         position: position,
         paint: Paint()..color = Colors.transparent,
       );

  @override
  bool onTapDown(TapDownEvent event) {
    onTap();
    return true;
  }
}
