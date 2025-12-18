// lib/utils/character_loader.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

/// Model dữ liệu player
class PlayerData {
  final String id;
  final String name;
  final String gender; // 'male' hoặc 'female'
  final int cultivationLevel; // 1, 2, 3
  final String currentRealm; // Ví dụ: "Luyện khí kỳ tầng 9"
  final int power; // Tu vi
  final int star; // Kim cương
  final int gold; // Vàng
  final String? avatarUrl; // URL avatar (optional)

  PlayerData({
    required this.id,
    required this.name,
    required this.gender,
    required this.cultivationLevel,
    required this.currentRealm,
    required this.power,
    this.star = 0,
    this.gold = 0,
    this.avatarUrl,
  });

  /// Parse từ JSON (API response)
  factory PlayerData.fromJson(Map<String, dynamic> json) {
    return PlayerData(
      id: json['id'] as String,
      name: json['name'] as String,
      gender: json['gender'] as String,
      cultivationLevel: json['cultivationLevel'] as int,
      currentRealm: json['currentRealm'] as String? ?? '',
      power: json['power'] as int? ?? 0,
      star: json['star'] as int? ?? 0,
      gold: json['gold'] as int? ?? 0,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  /// Convert sang JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'cultivationLevel': cultivationLevel,
      'currentRealm': currentRealm,
      'power': power,
      'star': star,
      'gold': gold,
      'avatarUrl': avatarUrl,
    };
  }

  /// Lấy đường dẫn hình ảnh character
  /// Pattern: assets/images/nv-{nam/nu}-{1/2/3}.png
  String get characterImagePath {
    final genderPrefix = gender.toLowerCase() == 'male' ? 'nam' : 'nu';
    return 'assets/images/nv-$genderPrefix-$cultivationLevel.png';
  }

  /// Lấy đường dẫn background theo level
  /// Pattern: assets/images/bg-tutien{1/2/3}.png
  String get backgroundImagePath {
    return 'assets/images/bg-tutien$cultivationLevel.png';
  }

  /// Format star hiển thị
  String get starDisplay {
    if (star >= 1000000) {
      return '${(star / 1000000).toStringAsFixed(1)}M';
    } else if (star >= 1000) {
      return '${(star / 1000).toStringAsFixed(1)}K';
    }
    return star.toString();
  }

  /// Format gold hiển thị
  String get goldDisplay {
    if (gold >= 1000000) {
      return '${(gold / 1000000).toStringAsFixed(1)}M';
    } else if (gold >= 1000) {
      return '${(gold / 1000).toStringAsFixed(1)}K';
    }
    return gold.toString();
  }

  @override
  String toString() =>
      'PlayerData(id: $id, name: $name, gender: $gender, level: $cultivationLevel)';
}

/// Loader để load player từ API response
class PlayerLoader {
  /// Load player từ JSON string (API response)
  static PlayerData fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString);
    return PlayerData.fromJson(json);
  }

  /// Load player từ Map
  static PlayerData fromMap(Map<String, dynamic> map) {
    return PlayerData.fromJson(map);
  }
}

/// Fake API responses để test
class FakeApiResponses {
  /// Response mẫu 1: Nam Level 1
  static const String player1 = '''
{
  "id": "player_001",
  "name": "Thiên Vận Tử",
  "gender": "male",
  "cultivationLevel": 1,
  "currentRealm": "Luyện khí kỳ tầng 9",
  "power": 10000,
  "star": 5000000,
  "gold": 12000000
}
''';

  /// Response mẫu 2: Nam Level 2
  static const String player2 = '''
{
  "id": "player_002",
  "name": "Minh Huyền Tử",
  "gender": "male",
  "cultivationLevel": 2,
  "currentRealm": "Trúc Cơ kỳ tầng 5",
  "power": 50000,
  "star": 8500000,
  "gold": 25000000
}
''';

  /// Response mẫu 3: Nam Level 3
  static const String player3 = '''
{
  "id": "player_003",
  "name": "Vô Cực Tử",
  "gender": "male",
  "cultivationLevel": 3,
  "currentRealm": "Kim Đan kỳ tầng 3",
  "power": 100000,
  "star": 15000000,
  "gold": 50000000
}
''';

  /// Response mẫu 4: Nữ Level 1
  static const String player4 = '''
{
  "id": "player_004",
  "name": "Thanh Linh Nữ",
  "gender": "female",
  "cultivationLevel": 1,
  "currentRealm": "Luyện khí kỳ tầng 8",
  "power": 9000,
  "star": 4500000,
  "gold": 11000000
}
''';

  /// Response mẫu 5: Nữ Level 2
  static const String player5 = '''
{
  "id": "player_005",
  "name": "Băng Tuyết Nữ",
  "gender": "female",
  "cultivationLevel": 2,
  "currentRealm": "Trúc Cơ kỳ tầng 7",
  "power": 60000,
  "star": 9000000,
  "gold": 28000000
}
''';

  /// Response mẫu 6: Nữ Level 3
  static const String player6 = '''
{
  "id": "player_006",
  "name": "Huyền Nữ Tiên",
  "gender": "female",
  "cultivationLevel": 3,
  "currentRealm": "Kim Đan kỳ tầng 9",
  "power": 150000,
  "star": 20000000,
  "gold": 65000000
}
''';

  /// Giả lập API call
  static Future<PlayerData> fetchPlayer() async {
    // Giả lập delay network
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Fake random response
    final responses = [player1, player2, player3, player4, player5, player6];
    final randomResponse = responses[DateTime.now().millisecond % responses.length];
    
    return PlayerLoader.fromJsonString(randomResponse);
  }

  /// Giả lập API call theo ID
  static Future<PlayerData> fetchPlayerById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    switch (id) {
      case 'player_001':
        return PlayerLoader.fromJsonString(player1);
      case 'player_002':
        return PlayerLoader.fromJsonString(player2);
      case 'player_003':
        return PlayerLoader.fromJsonString(player3);
      case 'player_004':
        return PlayerLoader.fromJsonString(player4);
      case 'player_005':
        return PlayerLoader.fromJsonString(player5);
      case 'player_006':
        return PlayerLoader.fromJsonString(player6);
      default:
        return PlayerLoader.fromJsonString(player1);
    }
  }
}

// ============ VÍ DỤ SỬ DỤNG ============

/// Ví dụ 1: Load player từ API response string
void exampleLoadPlayer() {
  final player = PlayerLoader.fromJsonString(FakeApiResponses.player1);

  print('Name: ${player.name}');
  print('Character Image: ${player.characterImagePath}');
  print('Background: ${player.backgroundImagePath}');
  print('Star: ${player.starDisplay}');
  print('Gold: ${player.goldDisplay}');
  // Output:
  // Name: Thiên Vận Tử
  // Character Image: assets/images/nv-nam-1.png
  // Background: assets/images/bg-tutien1.png
  // Star: 5.0M
  // Gold: 12.0M
}

/// Ví dụ 2: Giả lập gọi API
Future<void> exampleApiCall() async {
  print('Fetching player from API...');
  final player = await FakeApiResponses.fetchPlayer();
  
  print('Received: ${player.name}');
  print('Level: ${player.cultivationLevel}');
  print('Image: ${player.characterImagePath}');
}

/// Ví dụ 3: Sử dụng trong TienDoScreen
class TienDoScreenWithApi extends StatefulWidget {
  const TienDoScreenWithApi({Key? key}) : super(key: key);

  @override
  State<TienDoScreenWithApi> createState() => _TienDoScreenWithApiState();
}

class _TienDoScreenWithApiState extends State<TienDoScreenWithApi> {
  PlayerData? _player;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlayer();
  }

  Future<void> _loadPlayer() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      // Gọi API (giả lập)
      final player = await FakeApiResponses.fetchPlayer();

      setState(() {
        _player = player;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $_error'),
              ElevatedButton(
                onPressed: _loadPlayer,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_player == null) {
      return const Scaffold(
        body: Center(child: Text('No data')),
      );
    }

    // Hiển thị player
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset(
              _player!.backgroundImagePath,
              fit: BoxFit.cover,
            ),
          ),

          // Character
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  _player!.characterImagePath,
                  height: 200,
                ),
                const SizedBox(height: 20),
                Text(
                  _player!.name,
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _player!.currentRealm,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '⭐ ${_player!.starDisplay}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      '🪙 ${_player!.goldDisplay}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ví dụ 4: Real API integration (thay FakeApiResponses)
class PlayerApiService {
  static const String baseUrl = 'https://your-api.com';

  /// Gọi API thật để lấy player data
  static Future<PlayerData> getPlayerData(String userId) async {
    try {
      // TODO: Thay bằng http.get thật
      // final response = await http.get(
      //   Uri.parse('$baseUrl/player/$userId'),
      //   headers: {'Authorization': 'Bearer $token'},
      // );
      //
      // if (response.statusCode == 200) {
      //   return PlayerLoader.fromJsonString(response.body);
      // } else {
      //   throw Exception('Failed to load player: ${response.statusCode}');
      // }

      // Tạm thời dùng fake API
      return FakeApiResponses.fetchPlayerById(userId);
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
}