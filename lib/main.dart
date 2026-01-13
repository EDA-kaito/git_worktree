import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'じゃんけんゲーム',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const JankenGame(),
    );
  }
}

enum Hand { rock, paper, scissors }

enum GameResult { win, lose, draw }

class JankenGame extends StatefulWidget {
  const JankenGame({super.key});

  @override
  State<JankenGame> createState() => _JankenGameState();
}

class _JankenGameState extends State<JankenGame> {
  final Random _random = Random();
  Hand? _playerHand;
  Hand? _computerHand;
  GameResult? _result;

  int _totalGames = 0;
  int _wins = 0;
  int _losses = 0;
  int _draws = 0;

  String _getHandEmoji(Hand hand) {
    switch (hand) {
      case Hand.rock:
        return '✊';
      case Hand.paper:
        return '✋';
      case Hand.scissors:
        return '✌️';
    }
  }

  String _getHandName(Hand hand) {
    switch (hand) {
      case Hand.rock:
        return 'グー';
      case Hand.paper:
        return 'パー';
      case Hand.scissors:
        return 'チョキ';
    }
  }

  GameResult _determineResult(Hand player, Hand computer) {
    if (player == computer) {
      return GameResult.draw;
    }

    if ((player == Hand.rock && computer == Hand.scissors) ||
        (player == Hand.paper && computer == Hand.rock) ||
        (player == Hand.scissors && computer == Hand.paper)) {
      return GameResult.win;
    }

    return GameResult.lose;
  }

  void _playGame(Hand playerChoice) {
    final computerChoice = Hand.values[_random.nextInt(3)];
    final result = _determineResult(playerChoice, computerChoice);

    setState(() {
      _playerHand = playerChoice;
      _computerHand = computerChoice;
      _result = result;
      _totalGames++;

      switch (result) {
        case GameResult.win:
          _wins++;
          break;
        case GameResult.lose:
          _losses++;
          break;
        case GameResult.draw:
          _draws++;
          break;
      }
    });
  }

  double get _winRate {
    if (_totalGames == 0) return 0.0;
    return (_wins / _totalGames) * 100;
  }

  void _reset() {
    setState(() {
      _playerHand = null;
      _computerHand = null;
      _result = null;
      _totalGames = 0;
      _wins = 0;
      _losses = 0;
      _draws = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('じゃんけんゲーム'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        '勝率',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_winRate.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _winRate >= 50 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '総試合数: $_totalGames',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text('勝ち: $_wins', style: const TextStyle(color: Colors.green)),
                          Text('負け: $_losses', style: const TextStyle(color: Colors.red)),
                          Text('引き分け: $_draws', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_result != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('あなた', style: TextStyle(fontSize: 18)),
                        const SizedBox(height: 8),
                        Text(
                          _getHandEmoji(_playerHand!),
                          style: const TextStyle(fontSize: 64),
                        ),
                        Text(_getHandName(_playerHand!)),
                      ],
                    ),
                    const Text('VS', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    Column(
                      children: [
                        const Text('コンピュータ', style: TextStyle(fontSize: 18)),
                        const SizedBox(height: 8),
                        Text(
                          _getHandEmoji(_computerHand!),
                          style: const TextStyle(fontSize: 64),
                        ),
                        Text(_getHandName(_computerHand!)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _result == GameResult.win
                      ? 'あなたの勝ち!'
                      : _result == GameResult.lose
                          ? 'あなたの負け...'
                          : '引き分け',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: _result == GameResult.win
                        ? Colors.green
                        : _result == GameResult.lose
                            ? Colors.red
                            : Colors.orange,
                  ),
                ),
                const SizedBox(height: 32),
              ],
              const Text(
                '手を選んでください',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _HandButton(
                    hand: Hand.rock,
                    onPressed: () => _playGame(Hand.rock),
                  ),
                  _HandButton(
                    hand: Hand.paper,
                    onPressed: () => _playGame(Hand.paper),
                  ),
                  _HandButton(
                    hand: Hand.scissors,
                    onPressed: () => _playGame(Hand.scissors),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('リセット'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HandButton extends StatelessWidget {
  final Hand hand;
  final VoidCallback onPressed;

  const _HandButton({
    required this.hand,
    required this.onPressed,
  });

  String _getHandEmoji(Hand hand) {
    switch (hand) {
      case Hand.rock:
        return '✊';
      case Hand.paper:
        return '✋';
      case Hand.scissors:
        return '✌️';
    }
  }

  String _getHandName(Hand hand) {
    switch (hand) {
      case Hand.rock:
        return 'グー';
      case Hand.paper:
        return 'パー';
      case Hand.scissors:
        return 'チョキ';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        children: [
          Text(
            _getHandEmoji(hand),
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 8),
          Text(
            _getHandName(hand),
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
