class PlayerRank {
  final String id;
  final String name;
  final String avatar;
  final int level;
  final int points;
  final int wins;
  final int losses;

  // rank được tính sau khi load, không phải từ JSON
  int rank = 0;

  PlayerRank({
    required this.id,
    required this.name,
    required this.avatar,
    required this.level,
    required this.points,
    required this.wins,
    required this.losses,
    this.rank = 0,
  });

  factory PlayerRank.fromJson(Map<String, dynamic> j) => PlayerRank(
    id: j['id'],
    name: j['name'],
    avatar: j['avatar'],
    level: j['level'],
    points: j['points'],
    wins: j['wins'],
    losses: j['losses'],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "avatar": avatar,
    "level": level,
    "points": points,
    "wins": wins,
    "losses": losses,
    "rank": rank,
  };
}

class RankingResponse {
  final List<PlayerRank> ranking;
  final PlayerRank myRank;

  RankingResponse({required this.ranking, required this.myRank});

  factory RankingResponse.fromJson(Map<String, dynamic> j) {
    // Parse danh sách player
    final list = (j['players'] as List)
        .map((e) => PlayerRank.fromJson(e))
        .toList();

    // Sort theo điểm giảm dần
    list.sort((a, b) => b.points.compareTo(a.points));

    // Gán rank dựa trên vị trí trong list
    for (int i = 0; i < list.length; i++) {
      list[i].rank = i + 1;
    }

    // Parse my player
    final my = PlayerRank.fromJson(j['my_player']);

    // Tìm rank của chính mình (nếu có trong danh sách)
    final found = list.indexWhere((p) => p.id == my.id);
    if (found != -1)
      my.rank = found + 1;
    else {
      // Nếu không có trong top list → xếp theo điểm
      final higher = list.where((p) => p.points > my.points).length;
      my.rank = higher + 1;
    }

    return RankingResponse(ranking: list, myRank: my);
  }

  Map<String, dynamic> toJson() => {
    "ranking": ranking.map((p) => p.toJson()).toList(),
    "my_rank": myRank.toJson(),
  };
}
