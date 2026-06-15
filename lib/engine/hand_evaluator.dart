import '../models/card_model.dart';
import '../models/hand_model.dart';

class HandEvaluator {
  static int calculateValue(List<CardModel> cards) {
    int total = 0;
    int aceCount = 0;
    for (final card in cards) {
      if (!card.isFaceUp) continue;
      if (card.isAce) {
        aceCount++;
        total += 11;
      } else {
        total += card.value;
      }
    }
    while (total > 21 && aceCount > 0) {
      total -= 10;
      aceCount--;
    }
    return total;
  }

  static bool isSoft(List<CardModel> cards) {
    int total = 0;
    int aceCount = 0;
    for (final card in cards) {
      if (!card.isFaceUp) continue;
      if (card.isAce) {
        aceCount++;
        total += 11;
      } else {
        total += card.value;
      }
    }
    if (aceCount == 0) return false;
    while (total > 21 && aceCount > 0) {
      total -= 10;
      aceCount--;
    }
    return aceCount > 0 && total <= 21;
  }

  static bool isBust(List<CardModel> cards) => calculateValue(cards) > 21;

  static bool isBlackjack(List<CardModel> cards) =>
      cards.length == 2 && calculateValue(cards) == 21;

  // Dealer must hit on soft 17 (H17 rule)
  static bool dealerMustHit(List<CardModel> cards) {
    final val = calculateValue(cards);
    if (val < 17) return true;
    if (val == 17 && isSoft(cards)) return true; // H17
    return false;
  }

  // Compare final hands - returns positive for player win, 0 for push, negative for dealer win
  static int compareHands(HandModel player, List<CardModel> dealerCards) {
    if (player.isSurrendered) return -1;
    if (player.isBust) return -1;

    final dealerValue = calculateValue(dealerCards);
    final dealerBust = dealerValue > 21;

    if (dealerBust) return 1;

    final playerValue = player.value;
    if (playerValue > dealerValue) return 1;
    if (playerValue < dealerValue) return -1;
    return 0;
  }
}
