// cultivation_data.dart

class CultivationData {
  /// Fake JSON data cho hệ thống tu tiên
  static Map<String, dynamic> getFakeData() {
    return {
      "player": {
        "id": "player_001",
        "name": "Tiêu Viêm",
        "currentExp": "356668788",
        "currentRealm": 3,
        "currentLayer": 5,
        "totalExp": "450000000",
        "createdAt": "2024-01-15T08:30:00Z",
        "lastUpdated": "2025-01-15T10:45:30Z",
      },
      "realms": [
        {
          "id": 1,
          "name": "Luyện Khí",
          "nameEn": "Qi Refining",
          "description": "Giai đoạn đầu tiên của con đường tu tiên",
          "totalLayers": 7,
          "expPerLayer": [
            "10000",
            "25000",
            "50000",
            "100000",
            "200000",
            "400000",
            "800000",
          ],
          "bonusStats": {"hp": 100, "attack": 10, "defense": 5},
          "unlockSkills": ["basic_attack", "meditation"],
          "color": "#8B4513",
        },
        {
          "id": 2,
          "name": "Trúc Cơ",
          "nameEn": "Foundation Establishment",
          "description": "Xây dựng nền móng vững chắc cho tu tiên",
          "totalLayers": 7,
          "expPerLayer": [
            "1000000",
            "2000000",
            "4000000",
            "8000000",
            "16000000",
            "32000000",
            "64000000",
          ],
          "bonusStats": {"hp": 500, "attack": 50, "defense": 25},
          "unlockSkills": ["spirit_sword", "defensive_barrier"],
          "color": "#4169E1",
        },
        {
          "id": 3,
          "name": "Kim Đan",
          "nameEn": "Golden Core",
          "description": "Ngưng tụ kim đan trong đan điền",
          "totalLayers": 7,
          "expPerLayer": [
            "100000000",
            "200000000",
            "400000000",
            "800000000",
            "1600000000",
            "3200000000",
            "6400000000",
          ],
          "bonusStats": {"hp": 2000, "attack": 200, "defense": 100},
          "unlockSkills": ["golden_light", "core_explosion"],
          "color": "#FFD700",
        },
        {
          "id": 4,
          "name": "Nguyên Anh",
          "nameEn": "Nascent Soul",
          "description": "Ngưng tụ nguyên anh, có thể xuất khiếu",
          "totalLayers": 7,
          "expPerLayer": [
            "10000000000",
            "20000000000",
            "40000000000",
            "80000000000",
            "160000000000",
            "320000000000",
            "640000000000",
          ],
          "bonusStats": {"hp": 10000, "attack": 1000, "defense": 500},
          "unlockSkills": ["soul_separation", "void_travel"],
          "color": "#9370DB",
        },
        {
          "id": 5,
          "name": "Hóa Thần",
          "nameEn": "Soul Transformation",
          "description": "Hóa thần, ngưng tụ thần tính",
          "totalLayers": 7,
          "expPerLayer": [
            "1000000000000",
            "2000000000000",
            "4000000000000",
            "8000000000000",
            "16000000000000",
            "32000000000000",
            "64000000000000",
          ],
          "bonusStats": {"hp": 50000, "attack": 5000, "defense": 2500},
          "unlockSkills": ["divine_transformation", "heaven_defying"],
          "color": "#FF1493",
        },
        {
          "id": 6,
          "name": "Luyện Hư",
          "nameEn": "Void Refinement",
          "description": "Luyện hư, tẩy tủy phạt tủy",
          "totalLayers": 7,
          "expPerLayer": [
            "100000000000000",
            "200000000000000",
            "400000000000000",
            "800000000000000",
            "1600000000000000",
            "3200000000000000",
            "6400000000000000",
          ],
          "bonusStats": {"hp": 200000, "attack": 20000, "defense": 10000},
          "unlockSkills": ["void_mastery", "reality_manipulation"],
          "color": "#00CED1",
        },
        {
          "id": 7,
          "name": "Hợp Thể",
          "nameEn": "Body Integration",
          "description": "Hợp thể, thống nhất thân thể và linh hồn",
          "totalLayers": 7,
          "expPerLayer": [
            "10000000000000000",
            "20000000000000000",
            "40000000000000000",
            "80000000000000000",
            "160000000000000000",
            "320000000000000000",
            "640000000000000000",
          ],
          "bonusStats": {"hp": 1000000, "attack": 100000, "defense": 50000},
          "unlockSkills": ["perfect_unity", "immortal_body"],
          "color": "#FF4500",
        },
        {
          "id": 8,
          "name": "Đại Thừa",
          "nameEn": "Great Ascension",
          "description": "Đại thừa, sẵn sàng bay thăng",
          "totalLayers": 7,
          "expPerLayer": [
            "1000000000000000000",
            "2000000000000000000",
            "4000000000000000000",
            "8000000000000000000",
            "16000000000000000000",
            "32000000000000000000",
            "64000000000000000000",
          ],
          "bonusStats": {"hp": 5000000, "attack": 500000, "defense": 250000},
          "unlockSkills": ["ascension_preparation", "tribulation_resistance"],
          "color": "#FFD700",
        },
        {
          "id": 9,
          "name": "Độ Kiếp",
          "nameEn": "Tribulation Crossing",
          "description": "Vượt qua thiên kiếp để bay thăng",
          "totalLayers": 9,
          "expPerLayer": [
            "100000000000000000000",
            "200000000000000000000",
            "400000000000000000000",
            "800000000000000000000",
            "1600000000000000000000",
            "3200000000000000000000",
            "6400000000000000000000",
            "12800000000000000000000",
            "25600000000000000000000",
          ],
          "bonusStats": {"hp": 25000000, "attack": 2500000, "defense": 1250000},
          "unlockSkills": ["tribulation_cloud", "lightning_immunity"],
          "color": "#8A2BE2",
        },
        {
          "id": 10,
          "name": "Chân Tiên",
          "nameEn": "True Immortal",
          "description": "Chân tiên, bất tử bất diệt",
          "totalLayers": 9,
          "expPerLayer": [
            "10000000000000000000000",
            "20000000000000000000000",
            "40000000000000000000000",
            "80000000000000000000000",
            "160000000000000000000000",
            "320000000000000000000000",
            "640000000000000000000000",
            "1280000000000000000000000",
            "2560000000000000000000000",
          ],
          "bonusStats": {
            "hp": 100000000,
            "attack": 10000000,
            "defense": 5000000,
          },
          "unlockSkills": ["immortality", "universe_creation"],
          "color": "#FFFFFF",
        },
      ],
      "expGainSettings": {
        "autoGainEnabled": true,
        "intervalSeconds": 5,
        "minExpGain": 1000,
        "maxExpGain": 10000,
        "bonusMultipliers": {
          "meditation": 1.5,
          "cultivation_pill": 2.0,
          "heavenly_treasure": 5.0,
          "double_exp_event": 2.0,
        },
      },
      "achievements": [
        {
          "id": "first_breakthrough",
          "name": "Đột Phá Đầu Tiên",
          "description": "Hoàn thành đột phá tầng đầu tiên",
          "realmRequired": 1,
          "layerRequired": 2,
          "reward": {
            "exp": "50000",
            "items": ["spirit_stone_x10"],
          },
          "completed": true,
        },
        {
          "id": "golden_core",
          "name": "Kim Đan Thành Tựu",
          "description": "Đạt đến cảnh giới Kim Đan",
          "realmRequired": 3,
          "layerRequired": 1,
          "reward": {
            "exp": "5000000",
            "items": ["golden_core_pill", "spirit_stone_x100"],
          },
          "completed": false,
        },
      ],
      "inventory": {
        "cultivationPills": [
          {
            "id": "spirit_stone",
            "name": "Linh Thạch",
            "quantity": 1250,
            "expBonus": "1000",
            "rarity": "common",
          },
          {
            "id": "foundation_pill",
            "name": "Trúc Cơ Đan",
            "quantity": 45,
            "expBonus": "50000",
            "rarity": "rare",
          },
          {
            "id": "golden_core_pill",
            "name": "Kim Đan Linh Dược",
            "quantity": 5,
            "expBonus": "5000000",
            "rarity": "epic",
          },
        ],
        "equipment": [
          {
            "id": "spirit_sword",
            "name": "Linh Kiếm",
            "type": "weapon",
            "attack": 150,
            "equipped": true,
          },
          {
            "id": "jade_armor",
            "name": "Ngọc Giáp",
            "type": "armor",
            "defense": 100,
            "equipped": true,
          },
        ],
      },
      "statistics": {
        "totalPlayTime": 125600,
        "totalBreakthroughs": 18,
        "totalExpGained": "450000000",
        "monstersDefeated": 5420,
        "questsCompleted": 156,
      },
    };
  }

  /// Helper: Parse string to BigInt
  static BigInt parseBigInt(String value) {
    return BigInt.parse(value);
  }

  /// Lấy chỉ data của realms
  static List<Map<String, dynamic>> getRealms() {
    return List<Map<String, dynamic>>.from(getFakeData()['realms']);
  }

  /// Lấy data player
  static Map<String, dynamic> getPlayer() {
    return Map<String, dynamic>.from(getFakeData()['player']);
  }

  /// Lấy settings
  static Map<String, dynamic> getExpGainSettings() {
    return Map<String, dynamic>.from(getFakeData()['expGainSettings']);
  }

  /// Simulate API call với delay
  static Future<Map<String, dynamic>> fetchData() async {
    // await Future.delayed(const Duration(seconds: 1));
    return getFakeData();
  }

  /// Simulate API call player data
  static Future<Map<String, dynamic>> fetchPlayerData() async {
    // await Future.delayed(const Duration(milliseconds: 500));
    return getPlayer();
  }

  /// Simulate API call realms data
  static Future<List<Map<String, dynamic>>> fetchRealms() async {
    // await Future.delayed(const Duration(milliseconds: 800));
    return getRealms();
  }
}
