enum GamePhase {
  betting,
  dealing,
  playerInsurance,
  playerTurn,
  dealerTurn,
  resolving,
  result,
}

enum PlayerAction { hit, stand, doubleDown, split, surrender, insurance }

class BettingState {
  double currentBet;
  double? perfectPairsBet;
  double? twentyOnePlusThreeBet;

  BettingState({
    this.currentBet = 25.0,
    this.perfectPairsBet,
    this.twentyOnePlusThreeBet,
  });

  BettingState copyWith({
    double? currentBet,
    double? perfectPairsBet,
    double? twentyOnePlusThreeBet,
    bool clearPerfectPairs = false,
    bool clearTwentyOne = false,
  }) {
    return BettingState(
      currentBet: currentBet ?? this.currentBet,
      perfectPairsBet: clearPerfectPairs ? null : (perfectPairsBet ?? this.perfectPairsBet),
      twentyOnePlusThreeBet: clearTwentyOne ? null : (twentyOnePlusThreeBet ?? this.twentyOnePlusThreeBet),
    );
  }

  double get totalBet {
    double total = currentBet;
    if (perfectPairsBet != null) total += perfectPairsBet!;
    if (twentyOnePlusThreeBet != null) total += twentyOnePlusThreeBet!;
    return total;
  }
}
