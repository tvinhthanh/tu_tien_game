import 'dart:math';

/// Cảnh giới (Realm)
enum Realm {
  PhamNhan,
  LuyenKhi,
  TrucCo,
  KimDan,
  NguyenAnh,
  HoaThan,
  LuyenHu,
  HopThe,
  DaiThua,
  PhiThang,
}

/// Tầng ( mỗi realm có 7 tầng )
class RealmLevel {
  final Realm realm;
  final int tier; // 1–7

  RealmLevel(this.realm, this.tier);

  /// Tăng lên tầng kế tiếp hoặc cảnh giới mới
  RealmLevel nextLevel() {
    if (tier < 7) return RealmLevel(realm, tier + 1);
    final nextIndex = Realm.values.indexOf(realm) + 1;
    if (nextIndex >= Realm.values.length) return this; // max realm
    return RealmLevel(Realm.values[nextIndex], 1);
  }

  @override
  String toString() => '${realm.name} tầng $tier';
}

/// Item mô tả linh đan hoặc vật phẩm tu luyện
class Item {
  final String id;
  final String name;
  int quantity;
  final int quality; // 1-10
  final Duration timeout;
  final int baseExp; // exp cơ bản khi dùng
  DateTime? lastUsed;

  Item({
    required this.id,
    required this.name,
    this.quantity = 1,
    required this.quality,
    required this.timeout,
    required this.baseExp,
  });

  bool canUse() {
    if (lastUsed == null) return true;
    return DateTime.now().difference(lastUsed!) > timeout;
  }

  void markUsed() => lastUsed = DateTime.now();
}

/// Player thông tin nhân vật
class PlayerInfo {
  final String playerId;
  final String userId;
  int tuVi; // tổng tu vi
  RealmLevel realm;

  PlayerInfo({
    required this.playerId,
    required this.userId,
    this.tuVi = 0,
    RealmLevel? realm,
  }) : realm = realm ?? RealmLevel(Realm.PhamNhan, 1);
}

/// Log hành động
class TienDoLog {
  final String message;
  TienDoLog(this.message);
}

/// Hàm chính xử lý việc sử dụng item
Map<String, dynamic> useItem(PlayerInfo player, Item item) {
  final random = Random();
  final logs = <TienDoLog>[];

  if (!item.canUse()) {
    logs.add(
      TienDoLog(
        '[${DateTime.now().year}] ${player.userId} thử sử dụng ${item.name} nhưng vật phẩm đang hồi, chưa thể dùng.',
      ),
    );
    return {'player': player, 'logs': logs};
  }

  if (item.quantity <= 0) {
    logs.add(
      TienDoLog(
        '[${DateTime.now().year}] ${player.userId} không còn ${item.name} để sử dụng.',
      ),
    );
    return {'player': player, 'logs': logs};
  }

  item.markUsed();
  item.quantity--;

  // Random exp cơ bản (10–100%) dựa vào chất lượng
  int expGain = item.baseExp + random.nextInt(item.baseExp);
  double efficiency = 1.0;

  // Nếu tu vi thấp mà dùng đan cao cấp -> chỉ hấp thụ được 50%
  if (item.quality > (Realm.values.indexOf(player.realm.realm) + 2)) {
    efficiency = 0.5;
    logs.add(
      TienDoLog(
        '[${DateTime.now().year}] ${player.userId} dùng ${item.name}, nhưng tu vi quá thấp, chỉ hấp thu được 50%.',
      ),
    );
  }

  // Nếu tu vi cao mà dùng đồ cấp thấp -> giảm hiệu năng
  final diff = (Realm.values.indexOf(player.realm.realm) - item.quality);
  if (diff >= 1 && diff < 3) {
    efficiency -= random.nextDouble() * 0.1; // 3-10%
  } else if (diff >= 3) {
    efficiency -= random.nextDouble() * 0.4 + 0.3; // 30-70%
  }

  expGain = (expGain * efficiency).toInt();
  player.tuVi += expGain;

  logs.add(
    TienDoLog(
      '[${DateTime.now().year}] ${player.userId} sử dụng ${item.name}, tăng thêm $expGain tu vi.',
    ),
  );

  // Random cơ hội đột phá (nếu exp lớn)
  if (expGain > 5000 && random.nextInt(100) < 20) {
    player.realm = player.realm.nextLevel();
    logs.add(
      TienDoLog(
        '[${DateTime.now().year}] ${player.userId} đột phá thành công lên ${player.realm}!',
      ),
    );
  }

  return {'player': player, 'logs': logs};
}
