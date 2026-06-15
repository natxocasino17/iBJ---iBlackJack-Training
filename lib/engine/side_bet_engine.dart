import '../models/card_model.dart';

enum PerfectPairsResult { none, mixedPair, coloredPair, perfectPair }
enum TwentyOnePlusThreeResult { none, flush, straight, threeOfAKind, straightFlush, suitedThreeOfAKind }

class SideBetEngine {
  /// Perfect Pairs evaluation
  /// Requires exactly 2 player cards
  static ({PerfectPairsResult result, double multiplier}) evaluatePerfectPairs(
      List<CardModel> playerCards) {
    if (playerCards.length < 2) {
      return (result: PerfectPairsResult.none, multiplier: 0);
    }
    final c1 = playerCards[0];
    final c2 = playerCards[1];

    if (c1.rank != c2.rank) {
      return (result: PerfectPairsResult.none, multiplier: 0);
    }

    // Same rank → at minimum a mixed pair
    if (c1.suit == c2.suit) {
      // Perfect Pair: same rank AND same suit (impossible with 1 deck but possible multi-deck)
      return (result: PerfectPairsResult.perfectPair, multiplier: 25.0);
    }

    // Colored pair: same color (both red or both black) but different suits
    if (c1.isRed == c2.isRed) {
      return (result: PerfectPairsResult.coloredPair, multiplier: 12.0);
    }

    // Mixed pair: same rank, different color
    return (result: PerfectPairsResult.mixedPair, multiplier: 6.0);
  }

  /// 21+3 evaluation using player's first 2 cards + dealer upcard
  static ({TwentyOnePlusThreeResult result, double multiplier}) evaluate21Plus3(
      List<CardModel> playerCards, CardModel dealerUpcard) {
    if (playerCards.length < 2) {
      return (result: TwentyOnePlusThreeResult.none, multiplier: 0);
    }

    final cards = [playerCards[0], playerCards[1], dealerUpcard];
    final ranks = cards.map((c) => c.rank).toList();
    final suits = cards.map((c) => c.suit).toList();

    final isFlush = suits.toSet().length == 1;
    final rankValues = ranks.map((r) => _rankOrder(r)).toList()..sort();
    final isStraight = _isStraight(rankValues);
    final isThreeOfAKind = ranks.toSet().length == 1;

    if (isFlush && isThreeOfAKind) {
      return (result: TwentyOnePlusThreeResult.suitedThreeOfAKind, multiplier: 100.0);
    }
    if (isFlush && isStraight) {
      return (result: TwentyOnePlusThreeResult.straightFlush, multiplier: 40.0);
    }
    if (isThreeOfAKind) {
      return (result: TwentyOnePlusThreeResult.threeOfAKind, multiplier: 30.0);
    }
    if (isStraight) {
      return (result: TwentyOnePlusThreeResult.straight, multiplier: 10.0);
    }
    if (isFlush) {
      return (result: TwentyOnePlusThreeResult.flush, multiplier: 5.0);
    }
    return (result: TwentyOnePlusThreeResult.none, multiplier: 0);
  }

  static int _rankOrder(Rank rank) {
    switch (rank) {
      case Rank.ace: return 1;
      case Rank.two: return 2;
      case Rank.three: return 3;
      case Rank.four: return 4;
      case Rank.five: return 5;
      case Rank.six: return 6;
      case Rank.seven: return 7;
      case Rank.eight: return 8;
      case Rank.nine: return 9;
      case Rank.ten: return 10;
      case Rank.jack: return 11;
      case Rank.queen: return 12;
      case Rank.king: return 13;
    }
  }

  static bool _isStraight(List<int> sorted) {
    if (sorted.length != 3) return false;
    // Normal straight
    if (sorted[1] == sorted[0] + 1 && sorted[2] == sorted[1] + 1) return true;
    // Ace-King-Queen straight
    if (sorted[0] == 1 && sorted[1] == 12 && sorted[2] == 13) return true;
    return false;
  }

  static String perfectPairsName(PerfectPairsResult r) {
    switch (r) {
      case PerfectPairsResult.none: return 'Sin combinación';
      case PerfectPairsResult.mixedPair: return 'Par Mixto (6:1)';
      case PerfectPairsResult.coloredPair: return 'Par de Color (12:1)';
      case PerfectPairsResult.perfectPair: return 'Par Perfecto (25:1)';
    }
  }

  static String twentyOneName(TwentyOnePlusThreeResult r) {
    switch (r) {
      case TwentyOnePlusThreeResult.none: return 'Sin combinación';
      case TwentyOnePlusThreeResult.flush: return 'Color (5:1)';
      case TwentyOnePlusThreeResult.straight: return 'Escalera (10:1)';
      case TwentyOnePlusThreeResult.threeOfAKind: return 'Trío (30:1)';
      case TwentyOnePlusThreeResult.straightFlush: return 'Escalera de Color (40:1)';
      case TwentyOnePlusThreeResult.suitedThreeOfAKind: return 'Trío de Color (100:1)';
    }
  }
}
