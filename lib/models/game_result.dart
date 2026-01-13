enum Hand {
  rock,
  paper,
  scissors;

  String get displayName {
    switch (this) {
      case Hand.rock:
        return 'グー';
      case Hand.paper:
        return 'パー';
      case Hand.scissors:
        return 'チョキ';
    }
  }
}

enum GameOutcome {
  win,
  lose,
  draw;

  String get displayName {
    switch (this) {
      case GameOutcome.win:
        return '勝ち';
      case GameOutcome.lose:
        return '負け';
      case GameOutcome.draw:
        return 'あいこ';
    }
  }
}

class GameResult {
  final DateTime timestamp;
  final Hand playerHand;
  final Hand computerHand;
  final GameOutcome outcome;

  GameResult({
    required this.timestamp,
    required this.playerHand,
    required this.computerHand,
    required this.outcome,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'playerHand': playerHand.index,
      'computerHand': computerHand.index,
      'outcome': outcome.index,
    };
  }

  factory GameResult.fromJson(Map<String, dynamic> json) {
    return GameResult(
      timestamp: DateTime.parse(json['timestamp']),
      playerHand: Hand.values[json['playerHand']],
      computerHand: Hand.values[json['computerHand']],
      outcome: GameOutcome.values[json['outcome']],
    );
  }
}
