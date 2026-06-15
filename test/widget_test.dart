import 'package:flutter_test/flutter_test.dart';
import 'package:iblackjack_training/engine/basic_strategy.dart';
import 'package:iblackjack_training/engine/card_counter.dart';
import 'package:iblackjack_training/models/card_model.dart';
import 'package:iblackjack_training/models/hand_model.dart';

void main() {
  group('Basic Strategy', () {
    test('Hard 16 vs 10 should surrender (basic)', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.nine),
        CardModel(Suit.spades, Rank.seven),
      ], bet: 10);
      final action = BasicStrategy.getOptimalAction(
        hand: hand,
        dealerUpcard: 10,
        canDouble: false,
        canSplit: false,
        canSurrender: true,
      );
      expect(action, 'R');
    });

    test('Pair of Aces should always split', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.ace),
        CardModel(Suit.spades, Rank.ace),
      ], bet: 10);
      final action = BasicStrategy.getOptimalAction(
        hand: hand,
        dealerUpcard: 6,
        canDouble: true,
        canSplit: true,
        canSurrender: true,
      );
      expect(action, 'P');
    });

    test('Hard 11 vs 6 should double', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.six),
        CardModel(Suit.spades, Rank.five),
      ], bet: 10);
      final action = BasicStrategy.getOptimalAction(
        hand: hand,
        dealerUpcard: 6,
        canDouble: true,
        canSplit: false,
        canSurrender: true,
      );
      expect(action, 'D');
    });
  });

  group('Hi-Lo Counter', () {
    test('Low cards increment count', () {
      final counter = CardCounter();
      counter.countCard(CardModel(Suit.hearts, Rank.two));
      counter.countCard(CardModel(Suit.spades, Rank.five));
      expect(counter.runningCount, 2);
    });

    test('High cards decrement count', () {
      final counter = CardCounter();
      counter.countCard(CardModel(Suit.hearts, Rank.ace));
      counter.countCard(CardModel(Suit.spades, Rank.king));
      expect(counter.runningCount, -2);
    });

    test('Mid cards are neutral', () {
      final counter = CardCounter();
      counter.countCard(CardModel(Suit.hearts, Rank.seven));
      counter.countCard(CardModel(Suit.spades, Rank.eight));
      counter.countCard(CardModel(Suit.diamonds, Rank.nine));
      expect(counter.runningCount, 0);
    });
  });

  group('Hand Evaluator', () {
    test('Soft hand with ace', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.ace),
        CardModel(Suit.spades, Rank.six),
      ], bet: 10);
      expect(hand.value, 17);
      expect(hand.isSoft, true);
    });

    test('Bust detection', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.ten),
        CardModel(Suit.spades, Rank.eight),
        CardModel(Suit.diamonds, Rank.six),
      ], bet: 10);
      expect(hand.isBust, true);
    });

    test('Blackjack detection', () {
      final hand = HandModel(cards: [
        CardModel(Suit.hearts, Rank.ace),
        CardModel(Suit.spades, Rank.king),
      ], bet: 10);
      expect(hand.isBlackjack, true);
    });
  });
}
