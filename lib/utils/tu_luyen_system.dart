import 'dart:math';
import 'package:flutter/foundation.dart';

/// -------------------------
/// 🧙‍♂️ Player / Người chơi
/// -------------------------
class PlayerInfo {
  final String playerId;
  final String userId;
  double tuVi; // năm tu vi
  int realm; // cảnh giới (ví dụ 1: Luyện Khí, 2: Trúc Cơ, ...)
  int floor; // tầng (1–7)
  List<String> logs;

  PlayerInfo({
    required this.playerId,
    required this.userId,
    this.tuVi = 0,
    this.realm = 1,
    this.floor = 1,
    List<String>? logs,
  }) : logs = logs ?? [];

  void addLog(String log) => logs.add(log);
}

/// -------------------------
/// 💊 Item / Vật phẩm
/// -------------------------
class Item {
  final String id;
  final String name;
  int quantity;
  final String quality; // thấp, trung, cao, tuyệt phẩm
  final Duration timeout; // thời gian chờ để dùng lại
  final double exp; // exp cơ bản (tăng tu vi)
  DateTime lastUsed;

  Item({
    required this.id,
    required this.name,
    required this.quantity,
    required this.quality,
    required this.timeout,
    required this.exp,
  }) : lastUsed = DateTime.fromMillisecondsSinceEpoch(0);
}

/// -------------------------
/// ⚙️ Hệ thống tu luyện
/// -------------------------

/// Tính hệ số hiệu suất hấp thu (dựa vào chênh cảnh giới)
double calculateEfficiency(PlayerInfo player, Item item) {
  int diff = itemQualityLevel(item.quality) - player.realm;
  if (diff >= 2) {
    return Random().nextDouble() * 0.4 + 0.3; // 30–70%
  } else if (diff == 1) {
    return Random().nextDouble() * 0.07 + 0.93; // 93–100%
  } else if (diff < 0) {
    return 0.5; // cảnh giới thấp → hấp thu 50%
  } else {
    return 1.0;
  }
}

/// Quy đổi phẩm chất item sang level
int itemQualityLevel(String quality) {
  switch (quality.toLowerCase()) {
    case 'thấp':
      return 1;
    case 'trung':
      return 2;
    case 'cao':
      return 3;
    case 'tuyệt phẩm':
      return 4;
    default:
      return 1;
  }
}

/// Dùng item → cập nhật tu vi + log
void useItem(PlayerInfo player, Item item) {
  if (item.quantity <= 0) {
    debugPrint('${item.name} đã hết!');
    return;
  }

  final now = DateTime.now();
  if (now.difference(item.lastUsed) < item.timeout) {
    debugPrint('${item.name} chưa thể dùng lại ngay.');
    return;
  }

  double efficiency = calculateEfficiency(player, item);
  double expGained = item.exp * efficiency;
  player.tuVi += expGained;
  item.quantity -= 1;
  item.lastUsed = now;

  String log = _generateLog(player, item, expGained, efficiency);
  player.addLog(log);
  debugPrint(log);
}

/// Sinh ngẫu nhiên log tu luyện (hiển thị trong Tiến Độ Tu Luyện)
String _generateLog(
  PlayerInfo player,
  Item item,
  double expGained,
  double efficiency,
) {
  List<String> templates = [
    '[Năm {year}] {name} uống {item}, hấp thu {eff}%, tăng thêm {exp} năm tu vi.',
    '[Năm {year}] {name} tu luyện cùng {item}, tâm pháp tương dung, lĩnh ngộ sâu sắc, tăng thêm {exp} năm tu vi.',
    '[Năm {year}] {name} sử dụng {item}, khí tức tăng vọt, tu vi tăng {exp} năm!',
    '[Năm {year}] {name} dùng {item}, chỉ hấp thu được {eff}%, thu hoạch {exp} năm tu vi.',
  ];

  final random = Random();
  String template = templates[random.nextInt(templates.length)];

  return template
      .replaceAll('{year}', (4320 + random.nextInt(100)).toString())
      .replaceAll('{name}', player.userId)
      .replaceAll('{item}', item.name)
      .replaceAll('{exp}', expGained.toStringAsFixed(0))
      .replaceAll('{eff}', (efficiency * 100).toStringAsFixed(0));
}

/// Hàm tiện dụng: Dùng nhiều item và trả về toàn bộ log
List<String> cultivate(PlayerInfo player, List<Item> items) {
  for (var item in items) {
    useItem(player, item);
  }
  return player.logs;
}

/// Hàm fake dữ liệu để test nhanh trong main
void testCultivation() {
  final player = PlayerInfo(
    playerId: 'P001',
    userId: 'Full Name',
    tuVi: 20000,
    realm: 2,
    floor: 4,
  );

  final items = [
    Item(
      id: 'I001',
      name: 'Tây Tuỳ Đan',
      quantity: 3,
      quality: 'cao',
      timeout: const Duration(seconds: 2),
      exp: Random().nextInt(90) + 10, // 10–100 năm
    ),
    Item(
      id: 'I002',
      name: 'Vạn Long Đan',
      quantity: 1,
      quality: 'tuyệt phẩm',
      timeout: const Duration(seconds: 2),
      exp: Random().nextInt(300) + 100,
    ),
  ];

  cultivate(player, items);

  debugPrint('\n=== Tổng Tu Vi: ${player.tuVi.toStringAsFixed(0)} năm ===');
  debugPrint('=== Nhật ký tu luyện ===');
  for (var log in player.logs) {
    debugPrint(log);
  }
}
