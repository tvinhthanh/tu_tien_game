import 'package:flame/components.dart';
import 'package:flutter/material.dart';

abstract class BaseTabContent extends PositionComponent {
  final Vector2 contentSize;
  bool _isVisible = true;

  BaseTabContent({required this.contentSize}) : super(size: contentSize);

  @override
  Future<void> onLoad() async {
    await buildContent();
  }

  /// ✅ Toggle visibility - controls rendering and input
  void setVisible(bool visible) {
    if (_isVisible == visible) return; // Không làm gì nếu đã đúng state

    _isVisible = visible;
    print('   ↳ ${runtimeType}.setVisible($visible)');
  }

  /// ✅ Override renderTree để skip rendering khi invisible
  @override
  void renderTree(Canvas canvas) {
    if (!_isVisible) return; // Skip toàn bộ subtree
    super.renderTree(canvas);
  }

  /// ✅ Getter để check visibility
  bool get isVisible => _isVisible;

  /// Abstract methods
  Future<void> buildContent();
  double calculateContentHeight();
}
