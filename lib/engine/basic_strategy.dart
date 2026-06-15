import '../models/hand_model.dart';

/// Perfect Basic Strategy for 6 decks, Dealer Hits Soft 17 (H17),
/// Double After Split (DAS), Late Surrender (LS).
///
/// Actions:
/// H  = Hit
/// S  = Stand
/// D  = Double (if not allowed → Hit)
/// Ds = Double (if not allowed → Stand)
/// P  = Split (pair)
/// Ph = Split (if not DAS → Hit)
/// Pp = Split (if not Re-split → treat as non-pair)
/// R  = Surrender (if not allowed → Hit)
/// Rs = Surrender (if not allowed → Stand)
/// Rp = Surrender (if not allowed → Split)
class BasicStrategy {
  // Dealer upcard index: 2→0, 3→1, 4→2, 5→3, 6→4, 7→5, 8→6, 9→7, 10→8, A→9
  static int _dealerIndex(int upcard) {
    if (upcard >= 2 && upcard <= 9) return upcard - 2;
    if (upcard == 10) return 8;
    if (upcard == 11) return 9; // Ace
    return 8;
  }

  // Hard hands indexed 4–20 (rows), dealer 2–A (cols)
  static const List<List<String>> _hard = [
    // 4
    ['H','H','H','H','H','H','H','H','H','H'],
    // 5
    ['H','H','H','H','H','H','H','H','H','H'],
    // 6
    ['H','H','H','H','H','H','H','H','H','H'],
    // 7
    ['H','H','H','H','H','H','H','H','H','H'],
    // 8
    ['H','H','H','H','H','H','H','H','H','H'],
    // 9
    ['H','D','D','D','D','H','H','H','H','H'],
    // 10
    ['D','D','D','D','D','D','D','D','H','H'],
    // 11
    ['D','D','D','D','D','D','D','D','D','D'],
    // 12
    ['H','H','S','S','S','H','H','H','H','H'],
    // 13
    ['S','S','S','S','S','H','H','H','H','H'],
    // 14
    ['S','S','S','S','S','H','H','H','H','H'],
    // 15
    ['S','S','S','S','S','H','H','H','R','R'],
    // 16
    ['S','S','S','S','S','H','H','R','R','R'],
    // 17
    ['S','S','S','S','S','S','S','S','S','S'],
    // 18
    ['S','S','S','S','S','S','S','S','S','S'],
    // 19
    ['S','S','S','S','S','S','S','S','S','S'],
    // 20
    ['S','S','S','S','S','S','S','S','S','S'],
  ];

  // Soft hands: A,2=13 through A,9=20 (index 0–7), dealer 2–A
  static const List<List<String>> _soft = [
    // A,2 (soft 13)
    ['H','H','H','D','D','H','H','H','H','H'],
    // A,3 (soft 14)
    ['H','H','H','D','D','H','H','H','H','H'],
    // A,4 (soft 15)
    ['H','H','D','D','D','H','H','H','H','H'],
    // A,5 (soft 16)
    ['H','H','D','D','D','H','H','H','H','H'],
    // A,6 (soft 17)
    ['H','D','D','D','D','H','H','H','H','H'],
    // A,7 (soft 18) - Ds = Double or Stand
    ['Ds','D','D','D','D','S','S','H','H','H'],
    // A,8 (soft 19)
    ['S','S','S','S','D','S','S','S','S','S'],
    // A,9 (soft 20)
    ['S','S','S','S','S','S','S','S','S','S'],
  ];

  // Pairs: 2,2 through A,A (index 0–12), dealer 2–A
  // Ph = Split if DAS; otherwise H
  static const List<List<String>> _pairs = [
    // 2,2
    ['P','P','P','P','P','P','H','H','H','H'],
    // 3,3
    ['P','P','P','P','P','P','H','H','H','H'],
    // 4,4
    ['H','H','H','Ph','Ph','H','H','H','H','H'],
    // 5,5 (treat as hard 10 — never split)
    ['D','D','D','D','D','D','D','D','H','H'],
    // 6,6
    ['P','P','P','P','P','H','H','H','H','H'],
    // 7,7
    ['P','P','P','P','P','P','H','H','H','H'],
    // 8,8
    ['P','P','P','P','P','P','P','P','P','Rp'],
    // 9,9
    ['P','P','P','P','P','S','P','P','S','S'],
    // 10,10
    ['S','S','S','S','S','S','S','S','S','S'],
    // A,A
    ['P','P','P','P','P','P','P','P','P','P'],
  ];

  static int _pairIndex(int cardValue) {
    // cardValue 2→0 ... 9→7, 10→8, 11(Ace)→9
    if (cardValue >= 2 && cardValue <= 9) return cardValue - 2;
    if (cardValue == 10) return 8;
    if (cardValue == 11) return 9;
    return 8;
  }

  /// Returns the optimal action for the given situation.
  /// dealerUpcard: 2–11 (11=Ace)
  /// canDouble, canSplit, canSurrender: whether those options are currently available
  static String getOptimalAction({
    required HandModel hand,
    required int dealerUpcard,
    required bool canDouble,
    required bool canSplit,
    required bool canSurrender,
  }) {
    final di = _dealerIndex(dealerUpcard);

    // Check pairs first
    if (hand.isPair && canSplit) {
      final pairVal = hand.cards[0].isAce ? 11 : hand.cards[0].value;
      final pi = _pairIndex(pairVal);
      String action = _pairs[pi][di];
      return _resolveAction(action, canDouble: canDouble, canSplit: canSplit, canSurrender: canSurrender);
    }

    // Check soft hands
    if (hand.isSoft && hand.value >= 13 && hand.value <= 20) {
      final softIndex = hand.value - 13;
      if (softIndex >= 0 && softIndex < _soft.length) {
        String action = _soft[softIndex][di];
        return _resolveAction(action, canDouble: canDouble, canSplit: false, canSurrender: canSurrender);
      }
    }

    // Hard hands
    final hv = hand.value;
    if (hv <= 4) return 'H';
    if (hv > 20) return 'S';
    final hardIndex = (hv - 4).clamp(0, _hard.length - 1);
    String action = _hard[hardIndex][di];
    return _resolveAction(action, canDouble: canDouble, canSplit: false, canSurrender: canSurrender);
  }

  static String _resolveAction(
    String action, {
    required bool canDouble,
    required bool canSplit,
    required bool canSurrender,
  }) {
    switch (action) {
      case 'D':
        return canDouble ? 'D' : 'H';
      case 'Ds':
        return canDouble ? 'D' : 'S';
      case 'P':
        return canSplit ? 'P' : 'H';
      case 'Ph':
        return canSplit ? 'P' : 'H';
      case 'Pp':
        return canSplit ? 'P' : 'S';
      case 'R':
        return canSurrender ? 'R' : 'H';
      case 'Rs':
        return canSurrender ? 'R' : 'S';
      case 'Rp':
        return canSurrender ? 'R' : (canSplit ? 'P' : 'H');
      default:
        return action;
    }
  }

  static String actionName(String code) {
    switch (code) {
      case 'H': return 'Pedir (Hit)';
      case 'S': return 'Plantarse (Stand)';
      case 'D': return 'Doblar (Double Down)';
      case 'P': return 'Dividir (Split)';
      case 'R': return 'Rendirse (Surrender)';
      default: return code;
    }
  }
}
