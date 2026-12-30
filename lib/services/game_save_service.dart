import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_model.dart';

class GameSaveService {
  static const String _playerKey = 'saved_player';

  static Future<void> savePlayer(Player player) async {
    final prefs = await SharedPreferences.getInstance();
    final playerJson = jsonEncode(player.toJson());
    await prefs.setString(_playerKey, playerJson);
  }

  static Future<Player?> loadPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    final playerJson = prefs.getString(_playerKey);
    
    if (playerJson != null) {
      final playerMap = jsonDecode(playerJson);
      return Player.fromJson(playerMap);
    }
    
    return null;
  }

  static Future<bool> hasSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_playerKey);
  }

  static Future<void> deleteSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_playerKey);
  }
}
