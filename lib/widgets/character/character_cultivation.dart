import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// 🎋 Màn Flame hiển thị nhân vật đang tu luyện.
class CharacterCultivationScene extends FlameGame {
  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Hiển thị overlay ngay khi load
    overlays.add('cultivationUI');
  }
}