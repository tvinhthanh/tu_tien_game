// models/battle_log.dart
class Opponent {
  final String id;
  final String name;
  final String avatar; // asset path
  final int? level;

  Opponent({
    required this.id,
    required this.name,
    required this.avatar,
    required this.level,
  });

  factory Opponent.fromJson(Map<String, dynamic> j) => Opponent(
    id: j['id'],
    name: j['name'],
    avatar: j['avatar'],
    level: j['level'],
  );
}

class BattleLog {
  final String id;
  final DateTime time;
  final Opponent opponent;
  final int expChange;
  final int spiritChange;
  final String result; // "WIN" | "LOSE"

  BattleLog({
    required this.id,
    required this.time,
    required this.opponent,
    required this.expChange,
    required this.spiritChange,
    required this.result,
  });

  factory BattleLog.fromJson(Map<String, dynamic> j) => BattleLog(
    id: j['id'],
    time: DateTime.parse(j['timestamp']),
    opponent: Opponent.fromJson(j['opponent']),
    expChange: j['exp_change'],
    spiritChange: j['spirit_change'],
    result: j['result'],
  );

  static List<BattleLog> listFromJson(Map<String, dynamic> root) =>
      (root['logs'] as List).map((e) => BattleLog.fromJson(e)).toList();
}
