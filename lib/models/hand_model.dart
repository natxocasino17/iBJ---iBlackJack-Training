import 'card_model.dart';

enum HandResult { playerBlackjack, playerWin, push, dealerWin, playerSurrender }
enum SideBetType { perfectPairs, twentyOnePlusThree }

class SideBet {
  final SideBetType type;
  final double amount;
  HandResult? result;
  double? payout;

  SideBet({required this.type, required this.amount});
}

class HandModel {
  final List<CardModel> cards;
  double bet;
  bool isDoubled;
  bool isSurrendered;
  bool isFromSplit;
  bool isSplitAce;
  HandResult? result;
  List<SideBet> sideBets;

  HandModel({
    List<CardModel>? cards,
    this.bet = 0,
    this.isDoubled = false,
    this.isSurrendered = false,
    this.isFromSplit = false,
    this.isSplitAce = false,
    this.result,
    List<SideBet>? sideBets,
  })  : cards = cards ?? [],
        sideBets = sideBets ?? [];

  void addCard(CardModel card) => cards.add(card);

  int get hardValue {
    int total = 0;
    for (final card in cards) {
      if (!card.isAce) total += card.value;
      else total += 1;
    }
    return total;
  }

  int get softValue {
    int total = 0;
    int aceCount = 0;
    for (final card in cards) {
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

  int get value => softValue;

  bool get isSoft {
    int total = 0;
    int aceCount = 0;
    for (final card in cards) {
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

  bool get isBust => value > 21;

  bool get isBlackjack =>
      cards.length == 2 && value == 21 && !isFromSplit;

  bool get isPair =>
      cards.length == 2 && cards[0].value == cards[1].value;

  bool get hasAcePair =>
      cards.length == 2 && cards[0].isAce && cards[1].isAce;

  // The "upcard" visible value for a single card hand
  int get upcardValue => cards.isNotEmpty ? cards[0].value : 0;

  bool get canDouble => cards.length == 2 && !isFromSplit;
  bool get canSplit => isPair && cards.length == 2;
  bool get canSurrender => cards.length == 2 && !isFromSplit;

  double get totalBet => isDoubled ? bet * 2 : bet;

  String get displayValue {
    if (isSoft && value <= 21) {
      final hard = hardValue;
      if (hard != value) return '$hard/$value';
    }
    return '$value';
  }
}
