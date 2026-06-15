import 'game_state.dart';

class HandRecord {
  final DateTime timestamp;
  final List<String> playerCards;
  final List<String> dealerCards;
  final double bet;
  final double netResult;
  final List<String> actionsToken;
  final List<String> optimalActions;
  final bool followedStrategy;
  final int runningCount;
  final double trueCount;
  final String? sideBetInfo;

  const HandRecord({
    required this.timestamp,
    required this.playerCards,
    required this.dealerCards,
    required this.bet,
    required this.netResult,
    required this.actionsToken,
    required this.optimalActions,
    required this.followedStrategy,
    required this.runningCount,
    required this.trueCount,
    this.sideBetInfo,
  });

  bool get wasError => !followedStrategy;

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'playerCards': playerCards,
        'dealerCards': dealerCards,
        'bet': bet,
        'netResult': netResult,
        'actionsToken': actionsToken,
        'optimalActions': optimalActions,
        'followedStrategy': followedStrategy,
        'runningCount': runningCount,
        'trueCount': trueCount,
        'sideBetInfo': sideBetInfo,
      };
}

class SessionStats {
  final List<HandRecord> hands;
  final DateTime startTime;
  DateTime? endTime;
  final double startingBankroll;
  double currentBankroll;

  SessionStats({
    required this.startingBankroll,
    double? currentBankroll,
    DateTime? startTime,
  })  : hands = [],
        startTime = startTime ?? DateTime.now(),
        currentBankroll = currentBankroll ?? startingBankroll;

  int get totalHands => hands.length;
  int get errorsCount => hands.where((h) => h.wasError).length;
  int get correctCount => hands.where((h) => !h.wasError).length;

  double get strategyAccuracy =>
      totalHands == 0 ? 100.0 : (correctCount / totalHands) * 100.0;

  double get netProfit => currentBankroll - startingBankroll;

  double get winRate {
    final wins = hands.where((h) => h.netResult > 0).length;
    return totalHands == 0 ? 0 : (wins / totalHands) * 100.0;
  }

  void addHand(HandRecord record) => hands.add(record);
}
