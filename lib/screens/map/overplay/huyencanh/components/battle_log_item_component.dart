import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/models/combat/battle_log.dart';
import 'dart:ui' as ui;

import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/circle_avatar.dart';

/// Text renderer nhanh
TextPaint _tp(
  double size,
  Color c, {
  FontWeight fw = FontWeight.w600,
  double? height,
}) => TextPaint(
  style: TextStyle(color: c, fontSize: size, fontWeight: fw, height: height),
);

String formatDateHM(DateTime t) {
  final dd = t.day.toString().padLeft(2, '0');
  final mm = t.month.toString().padLeft(2, '0');
  final HH = t.hour.toString().padLeft(2, '0');
  final MM = t.minute.toString().padLeft(2, '0');
  return '$dd/$mm $HH:$MM';
}

String kFormatSigned(int v) {
  final sign = v < 0 ? '-' : '+';
  final k = (v.abs() / 1000).toStringAsFixed(2).replaceAll('.', ',');
  return '$sign$k'
      'k';
}

/// Item UI cho 1 dòng BattleLog (tự load IconMini.png)
class BattleLogItemComponent extends PositionComponent with HasGameRef {
  final BattleLog data;
  final double width;
  final double height;

  /// Key icon
  final String expIconKey;
  final String spiritIconKey;
  final String sectIconKey;
  final String sectIconKey2;
  final double leftGap; // NEW: khoảng cách badge/time -> avatar
  final double nameGap; // NEW: khoảng cách avatar -> tên

  BattleLogItemComponent({
    required this.data,
    required this.width,
    this.height = 80,
    this.expIconKey = 'attack',
    this.spiritIconKey = 'heart',
    this.sectIconKey = 'swordsoutline',
    this.sectIconKey2 = 'shieldoutline',
    this.leftGap = 72, // default cũ
    this.nameGap = 12, // default cũ
  }) {
    size = Vector2(width, height);
    anchor = Anchor.topLeft;
  }

  late ui.Image _miniIconSheet;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 🧩 Load spritesheet icon từ Flame cache (chỉ lần đầu)
    _miniIconSheet = await gameRef.images.load('items/IconMini.png');

    const leftPad = 14.0;
    const avatarSize = 44.0;
    const winSize = 56.0;
    final yCenter = size.y / 2;
    final rightEdge = size.x - 12;

    // === WIN/LOSE badge
    final winCenter = Vector2(rightEdge - winSize / 2, yCenter);
    final badgeSprite = await Sprite.load('backgrounds/ChamMuc.png');
    add(
      SpriteComponent(
        sprite: badgeSprite,
        size: Vector2.all(winSize),
        position: winCenter,
        anchor: Anchor.center,
      ),
    );
    add(
      TextComponent(
        text: data.result,
        position: winCenter,
        anchor: Anchor.center,
        textRenderer: _tp(
          16,
          data.result == 'WIN' ? const Color(0xFFFFD54F) : Colors.white,
          fw: FontWeight.w800,
        ),
      ),
    );

    // === Stats (EXP / Spirit)
    final statRightX = size.x - winSize - 16 - 80;
    final expSprite = await _spriteFromKey(expIconKey);
    final spiritSprite = await _spriteFromKey(spiritIconKey);

    add(
      SpriteComponent(
        sprite: expSprite,
        size: Vector2(16, 16),
        position: Vector2(statRightX, yCenter - 12),
        anchor: Anchor.centerLeft,
      ),
    );

    add(
      TextComponent(
        text: kFormatSigned(data.expChange),
        position: Vector2(statRightX + 20, yCenter - 12),
        anchor: Anchor.centerLeft,
        textRenderer: _tp(
          16,
          data.expChange >= 0 ? const Color(0xFF16A34A) : Colors.red,
        ),
      ),
    );

    add(
      SpriteComponent(
        sprite: spiritSprite,
        size: Vector2(16, 16),
        position: Vector2(statRightX, yCenter + 12),
        anchor: Anchor.centerLeft,
      ),
    );

    add(
      TextComponent(
        text:
            (data.spiritChange >= 0 ? '+' : '') + data.spiritChange.toString(),
        position: Vector2(statRightX + 20, yCenter + 12),
        anchor: Anchor.centerLeft,
        textRenderer: _tp(
          16,
          data.spiritChange >= 0 ? const Color(0xFF10B981) : Colors.red,
        ),
      ),
    );

    // ===== Badge + time (bên trái)
    final sectSprite = await _spriteFromKey(sectIconKey);
    final sectSprite2 = await _spriteFromKey(sectIconKey2);
    add(
      SpriteComponent(
        sprite: sectSprite,
        size: Vector2(28, 28),
        position: Vector2(leftPad, yCenter - 10),
        anchor: Anchor.centerLeft,
      ),
    );
    add(
      SpriteComponent(
        sprite: sectSprite2,
        size: Vector2(28, 28),
        position: Vector2(leftPad + 30, yCenter - 10),
        anchor: Anchor.centerLeft,
      ),
    );
    add(
      TextComponent(
        text: formatDateHM(data.time),
        position: Vector2(leftPad, yCenter + 16),
        anchor: Anchor.centerLeft,
        textRenderer: _tp(12, const Color(0xFF93A2B1), fw: FontWeight.w500),
      ),
    );

    // === Avatar
    final avatarX = 110.0;
    add(
      CircleComponent(
        radius: avatarSize / 2,
        position: Vector2(avatarX, yCenter),
        anchor: Anchor.center,
        paint: Paint()..color = Colors.black.withOpacity(0.12),
      ),
    );

    add(
      CircleAvatarComponent(
          imagePath: data.opponent.avatar, // truyền String path thay vì Sprite
          radius: avatarSize / 2,
        )
        ..anchor = Anchor.center
        ..position = Vector2(avatarX, yCenter),
    );

    // === Tên
    final nameX = avatarX + avatarSize / 2 + 8;
    add(
      TextComponent(
        text: data.opponent.name,
        position: Vector2(nameX, yCenter - 10),
        anchor: Anchor.centerLeft,
        textRenderer: _tp(14, const Color(0xFF4B5563), fw: FontWeight.w700),
      ),
    );
    add(
      TextComponent(
        text: getLevelStage(data.opponent.level!),
        position: Vector2(nameX, yCenter + 10),
        anchor: Anchor.centerLeft,
        textRenderer: _tp(14, const Color(0xFF4B5563), fw: FontWeight.w700),
      ),
    );
    // === Divider
    add(
      RectangleComponent(
        position: Vector2(0, size.y - 1),
        size: Vector2(size.x, 1),
        anchor: Anchor.topLeft,
        paint: Paint()..color = Colors.white.withOpacity(0.06),
      ),
    );
  }

  /// 🔹 Helper: tạo sprite từ key trong spriteMap()
  Future<Sprite> _spriteFromKey(String key) async {
    final coords = GetMiniIcon.getCoords(key);
    if (coords != null) {
      return spriteAtImageRect(
        _miniIconSheet,
        gridX: coords.item1,
        gridY: coords.item2,
        tileWidth: 284,
        tileHeight: 300,
      );
    }
    // fallback
    return spriteAtImageRect(
      _miniIconSheet,
      gridX: 1,
      gridY: 1,
      tileWidth: 284,
      tileHeight: 300,
    );
  }
}

String getLevelStage(int lv) {
  String stage;

  if (lv >= 1 && lv <= 3) {
    stage = 'Sơ Kỳ';
  } else if (lv >= 4 && lv <= 6) {
    stage = 'Trung Kỳ';
  } else if (lv >= 7 && lv <= 9) {
    stage = 'Hậu Kỳ';
  } else if (lv == 10) {
    stage = 'Đại Viên Mãn';
  } else {
    stage = 'Vô Danh Cảnh'; // fallback nếu lv ngoài phạm vi
  }

  return 'Lv $lv $stage';
}

/// 🔹 Helper: tải avatar từ URL hoặc asset
Future<Sprite> _loadAvatarSprite(String path) async {
  try {
    if (path.startsWith('http')) {
      // Tải ảnh từ Internet
      final networkBytes = await NetworkAssetBundle(Uri.parse(path)).load(path);
      final codec = await ui.instantiateImageCodec(
        networkBytes.buffer.asUint8List(),
      );
      final frame = await codec.getNextFrame();
      return Sprite(frame.image);
    } else {
      // Ảnh local asset (vd: assets/images/...)
      return await Sprite.load(path);
    }
  } catch (e) {
    debugPrint('⚠️ Lỗi load avatar: $e, dùng fallback');
    // fallback nếu lỗi
    return await Sprite.load('assets/images/default_avatar.png');
  }
}
