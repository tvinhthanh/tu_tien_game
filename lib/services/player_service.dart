// lib/services/player_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tu_tien_game/components/characters/character_Load.dart';

/// Service quản lý player data
class PlayerService {
  static const String _keyHasCharacter = 'has_character';
  static const String _keyPlayerData = 'player_data';

  /// Check xem user đã có nhân vật chưa
  static Future<bool> hasCharacter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasCharacter) ?? false;
  }

  /// Lưu player data
  static Future<void> savePlayer(PlayerData player) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Lưu flag có character
    await prefs.setBool(_keyHasCharacter, true);
    
    // Lưu player data dạng JSON
    final jsonString = jsonEncode(player.toJson());
    await prefs.setString(_keyPlayerData, jsonString);
  }

  /// Load player data
  static Future<PlayerData?> getPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    
    final hasChar = prefs.getBool(_keyHasCharacter) ?? false;
    if (!hasChar) return null;
    
    final jsonString = prefs.getString(_keyPlayerData);
    if (jsonString == null) return null;
    
    return PlayerLoader.fromJsonString(jsonString);
  }

  /// Xóa player data (reset game)
  static Future<void> deletePlayer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHasCharacter);
    await prefs.remove(_keyPlayerData);
  }

  /// Tạo player mới từ form tạo nhân vật
  static Future<PlayerData> createNewPlayer({
    required String name,
    required String gender,
  }) async {
    final newPlayer = PlayerData(
      id: 'player_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      gender: gender,
      cultivationLevel: 1, // Bắt đầu từ level 1
      currentRealm: 'Luyện khí kỳ tầng 1',
      power: 100,
      star: 1000,
      gold: 5000,
    );
    
    // Lưu vào local storage
    await savePlayer(newPlayer);
    
    return newPlayer;
  }

  /// Update player data (khi level up, kiếm vàng...)
  static Future<void> updatePlayer(PlayerData player) async {
    await savePlayer(player);
  }
}