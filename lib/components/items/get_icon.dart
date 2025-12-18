import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:tu_tien_game/utils/spritesheet_utils.dart';

/// Loader cho một sheet icon duy nhất
class GetIconSheet {
  final Images images;
  final String assetPath;
  final int rows;
  final int cols;
  final double tileSize;

  ui.Image? _image;

  /// Map tên -> vị trí (gridX, gridY), đánh số từ 1
  final Map<String, _GridPos> _nameMap;

  GetIconSheet({
    required this.images,
    required this.assetPath,
    required this.rows,
    required this.cols,
    required this.tileSize,
    Map<String, _GridPos>? nameMap,
  }) : _nameMap = nameMap ?? {};

  Future<void> load() async {
    _image = await images.load(assetPath);
    if (kDebugMode) {
      debugPrint(
        '[GetIconSheet] loaded: $assetPath '
        '(${_image!.width}x${_image!.height}), grid: $cols x $rows, tile: $tileSize',
      );
    }
  }

  /// Đăng ký/thêm key -> vị trí
  void register(String key, int gridX, int gridY) {
    _nameMap[key] = _GridPos(gridX, gridY);
  }

  /// Lấy sprite theo key
  Future<Sprite> spriteByKey(String key) async {
    final pos = _nameMap[key];
    if (pos == null) {
      if (kDebugMode) {
        debugPrint('[GetIconSheet] key "$key" not found, fallback (1,1)');
      }
      return spriteAt(1, 1);
    }
    return spriteAt(pos.x, pos.y);
  }

  /// Lấy sprite theo tọa độ lưới (1-based)
  Future<Sprite> spriteAt(int gridX, int gridY) async {
    if (_image == null) {
      throw StateError('Call load() before requesting sprites.');
    }
    // Giới hạn trong [1..cols], [1..rows]
    final gx = gridX.clamp(1, cols);
    final gy = gridY.clamp(1, rows);

    return spriteAtImageTrimmed(_image!, gridX: gx, gridY: gy, tile: tileSize);
  }
}

class _GridPos {
  final int x;
  final int y;
  const _GridPos(this.x, this.y);
}
