import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_result.dart';

class GameHistoryService {
  static const String _historyKey = 'game_history';

  Future<void> saveResult(GameResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();
    history.add(result);

    final jsonList = history.map((e) => e.toJson()).toList();
    await prefs.setString(_historyKey, jsonEncode(jsonList));
  }

  Future<List<GameResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_historyKey);

    if (jsonString == null) {
      return [];
    }

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((e) => GameResult.fromJson(e)).toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  Future<Map<String, int>> getStatistics() async {
    final history = await getHistory();

    int wins = 0;
    int losses = 0;
    int draws = 0;

    for (var result in history) {
      switch (result.outcome) {
        case GameOutcome.win:
          wins++;
          break;
        case GameOutcome.lose:
          losses++;
          break;
        case GameOutcome.draw:
          draws++;
          break;
      }
    }

    return {
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'total': history.length,
    };
  }
}
