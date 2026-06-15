import '../models/card_model.dart';
import '../models/hand_model.dart';
import '../models/game_state.dart';
import 'hand_evaluator.dart';
import 'basic_strategy.dart';
import 'deviations.dart';
import 'card_counter.dart';
import 'side_bet_engine.dart';

class BlackjackEngine {
  final DeckShoe shoe;
  final CardCounter counter;

  BlackjackEngine()
      : shoe = DeckShoe(),
        counter = CardCounter();

  // ─── Deal initial hand ───────────────────────────────────────────────────
  ({List<HandModel> playerHands, List<CardModel> dealerCards}) dealInitialHand(
      BettingState betting) {
    final playerHand = HandModel(bet: betting.currentBet);
    final dealerCards = <CardModel>[];

    // Standard deal: player, dealer, player, dealer (dealer 2nd card face down)
    final p1 = shoe.deal(faceUp: true);
    final d1 = shoe.deal(faceUp: true);
    final p2 = shoe.deal(faceUp: true);
    final d2 = shoe.deal(faceUp: false); // hole card

    playerHand.addCard(p1);
    playerHand.addCard(p2);
    dealerCards.addAll([d1, d2]);

    // Count visible cards
    counter.countCard(p1);
    counter.countCard(d1);
    counter.countCard(p2);
    // d2 is face down - counted when revealed

    // Add side bets to hand
    if (betting.perfectPairsBet != null && betting.perfectPairsBet! > 0) {
      playerHand.sideBets.add(SideBet(
        type: SideBetType.perfectPairs,
        amount: betting.perfectPairsBet!,
      ));
    }
    if (betting.twentyOnePlusThreeBet != null &&
        betting.twentyOnePlusThreeBet! > 0) {
      playerHand.sideBets.add(SideBet(
        type: SideBetType.twentyOnePlusThree,
        amount: betting.twentyOnePlusThreeBet!,
      ));
    }

    return (playerHands: [playerHand], dealerCards: dealerCards);
  }

  // ─── Evaluate side bets immediately after deal ───────────────────────────
  void evaluateSideBets(HandModel hand, List<CardModel> dealerCards) {
    for (final sb in hand.sideBets) {
      switch (sb.type) {
        case SideBetType.perfectPairs:
          final res = SideBetEngine.evaluatePerfectPairs(hand.cards);
          if (res.multiplier > 0) {
            sb.result = HandResult.playerWin;
            sb.payout = sb.amount * res.multiplier;
          } else {
            sb.result = HandResult.dealerWin;
            sb.payout = 0;
          }
          break;
        case SideBetType.twentyOnePlusThree:
          if (dealerCards.isNotEmpty) {
            final res = SideBetEngine.evaluate21Plus3(
                hand.cards, dealerCards[0]);
            if (res.multiplier > 0) {
              sb.result = HandResult.playerWin;
              sb.payout = sb.amount * res.multiplier;
            } else {
              sb.result = HandResult.dealerWin;
              sb.payout = 0;
            }
          }
          break;
      }
    }
  }

  // ─── Player actions ───────────────────────────────────────────────────────
  CardModel hit(HandModel hand) {
    final card = shoe.deal(faceUp: true);
    hand.addCard(card);
    counter.countCard(card);
    return card;
  }

  void stand(HandModel hand) {
    // No cards dealt; action recorded in provider
  }

  CardModel doubleDown(HandModel hand) {
    hand.isDoubled = true;
    hand.bet *= 2;
    return hit(hand);
  }

  List<HandModel> split(HandModel hand, double bet) {
    final c1 = hand.cards.removeAt(0);
    final c2 = hand.cards.removeAt(0);

    final h1 = HandModel(
      bet: bet,
      isFromSplit: true,
      isSplitAce: c1.isAce,
    );
    final h2 = HandModel(
      bet: bet,
      isFromSplit: true,
      isSplitAce: c1.isAce,
    );

    h1.addCard(c1);
    h2.addCard(c2);

    // Deal one card to each split hand
    final n1 = shoe.deal(faceUp: true);
    final n2 = shoe.deal(faceUp: true);
    h1.addCard(n1);
    h2.addCard(n2);
    counter.countCard(n1);
    counter.countCard(n2);

    // Split aces: only one card each, no more actions allowed
    return [h1, h2];
  }

  void surrender(HandModel hand) {
    hand.isSurrendered = true;
  }

  // ─── Dealer plays ─────────────────────────────────────────────────────────
  List<CardModel> playDealer(List<CardModel> dealerCards) {
    // Reveal hole card
    if (dealerCards.length >= 2 && !dealerCards[1].isFaceUp) {
      dealerCards[1].isFaceUp = true;
      counter.countCard(dealerCards[1]);
    }

    // Dealer hits until 17+ (H17: hit soft 17)
    while (HandEvaluator.dealerMustHit(dealerCards)) {
      final card = shoe.deal(faceUp: true);
      dealerCards.add(card);
      counter.countCard(card);
    }

    return dealerCards;
  }

  // ─── Resolve hands ────────────────────────────────────────────────────────
  double resolveHand({
    required HandModel playerHand,
    required List<CardModel> dealerCards,
    required bool dealerHasBlackjack,
  }) {
    double netChange = 0;

    if (playerHand.isSurrendered) {
      playerHand.result = HandResult.playerSurrender;
      netChange = -(playerHand.bet / 2);
      return netChange;
    }

    if (playerHand.isBlackjack) {
      if (dealerHasBlackjack) {
        playerHand.result = HandResult.push;
        return 0;
      } else {
        playerHand.result = HandResult.playerBlackjack;
        return playerHand.bet * 1.5; // 3:2 payout
      }
    }

    if (dealerHasBlackjack) {
      playerHand.result = HandResult.dealerWin;
      return -playerHand.bet;
    }

    final comparison = HandEvaluator.compareHands(playerHand, dealerCards);
    if (comparison > 0) {
      playerHand.result = HandResult.playerWin;
      netChange = playerHand.bet;
    } else if (comparison < 0) {
      playerHand.result = HandResult.dealerWin;
      netChange = -playerHand.bet;
    } else {
      playerHand.result = HandResult.push;
      netChange = 0;
    }

    return netChange;
  }

  double resolveSideBets(HandModel hand) {
    double total = 0;
    for (final sb in hand.sideBets) {
      if (sb.result == HandResult.playerWin) {
        total += sb.payout ?? 0;
      } else {
        total -= sb.amount;
      }
    }
    return total;
  }

  // ─── AI Advice ───────────────────────────────────────────────────────────
  AiAdvice getAdvice({
    required HandModel hand,
    required int dealerUpcard,
    required bool canDouble,
    required bool canSplit,
    required bool canSurrender,
    required bool insuranceAvailable,
  }) {
    final tc = counter.trueCount;
    final playerValue = hand.value;
    final isSoftHand = hand.isSoft;
    final isPairHand = hand.isPair;

    // Check insurance deviation
    if (insuranceAvailable && dealerUpcard == 11) {
      if (Deviations.shouldTakeInsurance(tc)) {
        return AiAdvice(
          action: 'Insurance',
          explanation:
              'El True Count (${tc.toStringAsFixed(1)}) es ≥ +3. '
              'La desviación del Illustrious 18 indica tomar el seguro.',
          isDeviation: true,
          trueCount: tc,
          runningCount: counter.runningCount,
        );
      }
    }

    // Check I18/Fab4 deviations
    final deviation = Deviations.getDeviation(
      playerValue: playerValue,
      isSoft: isSoftHand,
      isPair: isPairHand,
      dealerUpcard: dealerUpcard,
      trueCount: tc,
      canSurrender: canSurrender,
    );

    if (deviation != null) {
      final deviationName = _deviationName(deviation, playerValue, dealerUpcard);
      return AiAdvice(
        action: deviation,
        explanation:
            'DESVIACIÓN (TC=${tc.toStringAsFixed(1)}): $deviationName. '
            'El True Count justifica apartarse de la Estrategia Básica.',
        isDeviation: true,
        trueCount: tc,
        runningCount: counter.runningCount,
      );
    }

    // Basic strategy
    final action = BasicStrategy.getOptimalAction(
      hand: hand,
      dealerUpcard: dealerUpcard,
      canDouble: canDouble,
      canSplit: canSplit,
      canSurrender: canSurrender,
    );

    final explanation = _buildExplanation(
      action: action,
      hand: hand,
      dealerUpcard: dealerUpcard,
      isSoft: isSoftHand,
      isPair: isPairHand,
    );

    return AiAdvice(
      action: action,
      explanation: explanation,
      isDeviation: false,
      trueCount: tc,
      runningCount: counter.runningCount,
    );
  }

  String _deviationName(String action, int playerValue, int dealerUpcard) {
    final actionName = BasicStrategy.actionName(action);
    final dealerName = dealerUpcard == 11 ? 'As' : '$dealerUpcard';
    return '$actionName — $playerValue vs $dealerName';
  }

  String _buildExplanation({
    required String action,
    required HandModel hand,
    required int dealerUpcard,
    required bool isSoft,
    required bool isPair,
  }) {
    final dealerName = dealerUpcard == 11 ? 'As' : '$dealerUpcard';
    final handDesc = isSoft ? 'Soft ${hand.value}' : (isPair ? 'Par' : 'Hard ${hand.value}');

    switch (action) {
      case 'H':
        return '$handDesc vs $dealerName → Pedir carta. '
            'La EV esperada es mayor pidiendo que plantándose en esta situación.';
      case 'S':
        return '$handDesc vs $dealerName → Plantarse. '
            'El crupier tiene alta probabilidad de pasarse. Tu mano actual es suficientemente fuerte.';
      case 'D':
        return '$handDesc vs $dealerName → Doblar. '
            'Esta es tu situación con mayor ventaja. Máxima apuesta en una posición de EV+ elevado.';
      case 'P':
        return '${hand.cards[0].rankDisplay}s vs $dealerName → Dividir. '
            'Crear dos manos independientes aumenta la EV total en esta situación.';
      case 'R':
        return '$handDesc vs $dealerName → Rendirse. '
            'Recuperar el 50% de la apuesta es matemáticamente superior a jugar en esta posición adversa.';
      default:
        return 'Acción recomendada: ${BasicStrategy.actionName(action)}';
    }
  }

  // ─── Shoe management ────────────────────────────────────────────────────
  bool get shoeNeedsReshuffle => shoe.needsReshuffle;

  void reshuffleIfNeeded() {
    if (shoe.needsReshuffle) {
      shoe.reshuffle();
      counter.reset();
    }
  }
}

class AiAdvice {
  final String action;
  final String explanation;
  final bool isDeviation;
  final double trueCount;
  final int runningCount;

  const AiAdvice({
    required this.action,
    required this.explanation,
    required this.isDeviation,
    required this.trueCount,
    required this.runningCount,
  });

  String get actionDisplay => BasicStrategy.actionName(action);
}
