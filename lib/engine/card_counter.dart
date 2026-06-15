import '../models/card_model.dart';

class CardCounter {
  int _runningCount = 0;
  int _cardsDealt = 0;
  static const int totalCards = DeckShoe.numDecks * 52;

  int get runningCount => _runningCount;
  int get cardsDealt => _cardsDealt;

  double get decksRemaining {
    final remaining = (totalCards - _cardsDealt) / 52.0;
    return remaining < 0.5 ? 0.5 : remaining;
  }

  double get trueCount => _runningCount / decksRemaining;

  // Truncate to nearest integer (standard for betting decisions)
  int get trueCountInt => trueCount.truncate();

  void countCard(CardModel card) {
    if (!card.isFaceUp) return;
    _runningCount += card.hiLoValue;
    _cardsDealt++;
  }

  void countCards(List<CardModel> cards) {
    for (final card in cards) {
      countCard(card);
    }
  }

  void reset() {
    _runningCount = 0;
    _cardsDealt = 0;
  }

  /// Betting spread based on True Count
  /// Standard spread: 1 unit at TC ≤ 1, up to 12+ units at TC ≥ 5
  double recommendedBetMultiplier({double minBet = 10}) {
    final tc = trueCountInt;
    if (tc <= 1) return 1.0;
    if (tc == 2) return 2.0;
    if (tc == 3) return 4.0;
    if (tc == 4) return 8.0;
    return 12.0; // TC >= 5
  }

  String get countAdvice {
    final tc = trueCountInt;
    if (tc <= -2) return 'Conteo muy negativo: apuesta mínima';
    if (tc <= 0) return 'Conteo neutro: apuesta normal';
    if (tc <= 2) return 'Ventaja ligera: aumenta apuesta';
    if (tc <= 4) return 'Buena ventaja: apuesta fuerte';
    return 'Ventaja máxima: apuesta máxima';
  }
}
