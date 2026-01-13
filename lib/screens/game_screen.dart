import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_result.dart';
import '../services/game_history_service.dart';
import 'history_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameHistoryService _historyService = GameHistoryService();
  Hand? _playerHand;
  Hand? _computerHand;
  GameOutcome? _outcome;
  final Random _random = Random();

  void _playGame(Hand playerHand) {
    final computerHand = Hand.values[_random.nextInt(Hand.values.length)];
    final outcome = _determineOutcome(playerHand, computerHand);

    setState(() {
      _playerHand = playerHand;
      _computerHand = computerHand;
      _outcome = outcome;
    });

    // 履歴を保存
    final result = GameResult(
      timestamp: DateTime.now(),
      playerHand: playerHand,
      computerHand: computerHand,
      outcome: outcome,
    );
    _historyService.saveResult(result);
  }

  GameOutcome _determineOutcome(Hand player, Hand computer) {
    if (player == computer) {
      return GameOutcome.draw;
    }

    if ((player == Hand.rock && computer == Hand.scissors) ||
        (player == Hand.scissors && computer == Hand.paper) ||
        (player == Hand.paper && computer == Hand.rock)) {
      return GameOutcome.win;
    }

    return GameOutcome.lose;
  }

  String _getResultMessage() {
    if (_outcome == null) {
      return '手を選んでください';
    }
    switch (_outcome!) {
      case GameOutcome.win:
        return 'あなたの勝ち!';
      case GameOutcome.lose:
        return 'あなたの負け...';
      case GameOutcome.draw:
        return 'あいこです';
    }
  }

  Color _getResultColor() {
    if (_outcome == null) {
      return Colors.grey;
    }
    switch (_outcome!) {
      case GameOutcome.win:
        return Colors.green;
      case GameOutcome.lose:
        return Colors.red;
      case GameOutcome.draw:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('じゃんけん'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HistoryScreen(),
                ),
              );
            },
            tooltip: '履歴を見る',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 結果表示
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _getResultMessage(),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: _getResultColor(),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (_playerHand != null && _computerHand != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'あなた',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _getHandEmoji(_playerHand!),
                              style: const TextStyle(fontSize: 80),
                            ),
                            Text(
                              _playerHand!.displayName,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                        const Text(
                          'VS',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Column(
                          children: [
                            const Text(
                              'コンピュータ',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _getHandEmoji(_computerHand!),
                              style: const TextStyle(fontSize: 80),
                            ),
                            Text(
                              _computerHand!.displayName,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
            // ボタン
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildHandButton(Hand.rock),
                _buildHandButton(Hand.paper),
                _buildHandButton(Hand.scissors),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandButton(Hand hand) {
    return ElevatedButton(
      onPressed: () => _playGame(hand),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      child: Column(
        children: [
          Text(
            _getHandEmoji(hand),
            style: const TextStyle(fontSize: 50),
          ),
          const SizedBox(height: 5),
          Text(
            hand.displayName,
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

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
}
