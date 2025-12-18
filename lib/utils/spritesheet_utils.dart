// spritesheet_utils.dart
import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';

/// Thông tin về spritesheet
class SheetInfo {
  final int cols;
  final int rows;
  final double tile;
  final double spacing;
  final double offsetX;
  final double offsetY;

  const SheetInfo(
    this.cols,
    this.rows,
    this.tile, {
    this.spacing = 0,
    this.offsetX = 0,
    this.offsetY = 0,
  });

  @override
  String toString() =>
      'SheetInfo(cols: $cols, rows: $rows, tile: $tile, spacing: $spacing, offset: ($offsetX,$offsetY))';
}

/// Tính toán thông tin sheet
SheetInfo sheetInfo(
  ui.Image image, {
  double tile = 32,
  double spacing = 0,
  double offsetX = 0,
  double offsetY = 0,
}) {
  final cols = ((image.width - offsetX + spacing) / (tile + spacing)).floor();
  final rows = ((image.height - offsetY + spacing) / (tile + spacing)).floor();
  return SheetInfo(cols, rows, tile,
      spacing: spacing, offsetX: offsetX, offsetY: offsetY);
}

/// Lấy sprite tại vị trí (1-based)
Sprite spriteAtImage(
  ui.Image image, {
  required int gridX,
  required int gridY,
  double tile = 32,
  double spacing = 0,
  double offsetX = 0,
  double offsetY = 0,
}) {
  final info = sheetInfo(image,
      tile: tile, spacing: spacing, offsetX: offsetX, offsetY: offsetY);

  final col0 = gridX - 1;
  final row0 = gridY - 1;

  if (gridX < 1 || gridY < 1 || gridX > info.cols || gridY > info.rows) {
    throw RangeError(
      'Ô ($gridX, $gridY) vượt ngoài sheet: ${info.cols} cột × ${info.rows} hàng (tile=$tile).',
    );
  }

  final srcX = offsetX + col0 * (tile + spacing);
  final srcY = offsetY + row0 * (tile + spacing);

  return Sprite(
    image,
    srcPosition: Vector2(srcX, srcY),
    srcSize: Vector2.all(tile),
  );
}

/// Cắt sprite *sát mép nội dung không trong suốt*
Future<Sprite> spriteAtImageTrimmed(
  ui.Image image, {
  required int gridX,
  required int gridY,
  double tile = 32,
  double spacing = 0,
  double offsetX = 0,
  double offsetY = 0,
}) async {
  final sprite = spriteAtImage(
    image,
    gridX: gridX,
    gridY: gridY,
    tile: tile,
    spacing: spacing,
    offsetX: offsetX,
    offsetY: offsetY,
  );

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  sprite.render(canvas, position: Vector2.zero(), size: Vector2.all(tile));
  final picture = recorder.endRecording();
  final cropped = await picture.toImage(tile.toInt(), tile.toInt());

  // Tự tìm vùng pixel có alpha > 0
  final byteData =
      await cropped.toByteData(format: ui.ImageByteFormat.rawRgba);
  int left = tile.toInt(), right = 0, top = tile.toInt(), bottom = 0;
  for (int y = 0; y < tile; y++) {
    for (int x = 0; x < tile; x++) {
      final index = (y * tile.toInt() + x) * 4 + 3; // alpha
      final alpha = byteData!.getUint8(index);
      if (alpha > 0) {
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }
    }
  }

  final width = (right - left + 1).clamp(1, tile.toInt()).toDouble();
  final height = (bottom - top + 1).clamp(1, tile.toInt()).toDouble();

  return Sprite(
    cropped,
    srcPosition: Vector2(left.toDouble(), top.toDouble()),
    srcSize: Vector2(width, height),
  );
}
