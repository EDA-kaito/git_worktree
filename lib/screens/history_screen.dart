import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/game_result.dart';
import '../services/game_history_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final GameHistoryService _historyService = GameHistoryService();
  List<GameResult> _history = [];
  Map<String, int> _statistics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final history = await _historyService.getHistory();
    final statistics = await _historyService.getStatistics();

    setState(() {
      _history = history.reversed.toList();
      _statistics = statistics;
      _isLoading = false;
    });
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('履歴を削除'),
        content: const Text('すべての履歴を削除しますか?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _historyService.clearHistory();
      await _loadData();
    }
  }

  Color _getOutcomeColor(GameOutcome outcome) {
    switch (outcome) {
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
        title: const Text('対戦履歴'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearHistory,
              tooltip: '履歴をクリア',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? const Center(
                  child: Text(
                    '履歴がありません',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : Column(
                  children: [
                    // 統計情報
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            '勝ち',
                            _statistics['wins'] ?? 0,
                            Colors.green,
                          ),
                          _buildStatItem(
                            '負け',
                            _statistics['losses'] ?? 0,
                            Colors.red,
                          ),
                          _buildStatItem(
                            'あいこ',
                            _statistics['draws'] ?? 0,
                            Colors.orange,
                          ),
                          _buildStatItem(
                            '合計',
                            _statistics['total'] ?? 0,
                            Colors.blue,
                          ),
                        ],
                      ),
                    ),
                    // 履歴リスト
                    Expanded(
                      child: ListView.builder(
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final result = _history[index];
                          final dateFormat = DateFormat('yyyy/MM/dd HH:mm:ss');

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    _getOutcomeColor(result.outcome),
                                child: Text(
                                  result.outcome.displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${result.playerHand.displayName} vs ${result.computerHand.displayName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                dateFormat.format(result.timestamp),
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Icon(
                                _getOutcomeIcon(result.outcome),
                                color: _getOutcomeColor(result.outcome),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  IconData _getOutcomeIcon(GameOutcome outcome) {
    switch (outcome) {
      case GameOutcome.win:
        return Icons.emoji_events;
      case GameOutcome.lose:
        return Icons.sentiment_dissatisfied;
      case GameOutcome.draw:
        return Icons.remove_circle_outline;
    }
  }
}
