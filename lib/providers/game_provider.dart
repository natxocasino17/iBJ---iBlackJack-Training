import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../models/hand_model.dart';
import '../models/game_state.dart';
import '../models/session_record.dart';
import '../engine/blackjack_engine.dart';
import '../engine/basic_strategy.dart';
import '../engine/hand_evaluator.dart';

const double kStartingBankroll = 1000.0;
const double kMinBet = 1.0;
const double kMaxBet = 500.0;

class GameProvider extends ChangeNotifier {
  final BlackjackEngine _engine = BlackjackEngine();

  // ─── Bankroll ─────────────────────────────────────────────────────────────
  double _bankroll = kStartingBankroll;
  double get bankroll => _bankroll;

  void reloadBankroll() {
    _bankroll = kStartingBankroll;
    notifyListeners();
  }

  // ─── Game state ───────────────────────────────────────────────────────────
  GamePhase _phase = GamePhase.betting;
  GamePhase get phase => _phase;

  List<HandModel> _playerHands = [];
  List<HandModel> get playerHands => _playerHands;

  int _activeHandIndex = 0;
  int get activeHandIndex => _activeHandIndex;
  HandModel? get activeHand =>
      _playerHands.isNotEmpty ? _playerHands[_activeHandIndex] : null;

  List<CardModel> _dealerCards = [];
  List<CardModel> get dealerCards => _dealerCards;

  CardModel? get dealerUpcard =>
      _dealerCards.isNotEmpty ? _dealerCards[0] : null;

  bool _dealerHasBlackjack = false;
  bool get dealerHasBlackjack => _dealerHasBlackjack;

  bool _insuranceOffered = false;
  bool get insuranceOffered => _insuranceOffered;
  bool _insuranceTaken = false;

  // ─── Betting state ────────────────────────────────────────────────────────
  BettingState _betting = BettingState(currentBet: 25.0);
  BettingState get betting => _betting;

  void setBet(double amount) {
    final clamped = amount.clamp(kMinBet, kMaxBet.clamp(kMinBet, _bankroll));
    _betting = _betting.copyWith(currentBet: clamped);
    notifyListeners();
  }

  void addChip(double chip) {
    final newBet = (_betting.currentBet + chip).clamp(kMinBet, _bankroll);
    _betting = _betting.copyWith(currentBet: newBet);
    notifyListeners();
  }

  void clearBet() {
    _betting = BettingState(currentBet: kMinBet);
    notifyListeners();
  }

  void setPerfectPairsBet(double? amount) {
    if (amount != null && amount > 0 && amount <= _bankroll) {
      _betting = _betting.copyWith(perfectPairsBet: amount);
    } else {
      _betting = _betting.copyWith(clearPerfectPairs: true);
    }
    notifyListeners();
  }

  void setTwentyOneBet(double? amount) {
    if (amount != null && amount > 0 && amount <= _bankroll) {
      _betting = _betting.copyWith(twentyOnePlusThreeBet: amount);
    } else {
      _betting = _betting.copyWith(clearTwentyOne: true);
    }
    notifyListeners();
  }

  // ─── Dealer commentary ────────────────────────────────────────────────────
  String _dealerComment = '¡Haz tu apuesta, crack!';
  String get dealerComment => _dealerComment;
  bool _dealerAnimating = false;
  bool get dealerAnimating => _dealerAnimating;

  static const List<String> _lossQuotes = [
    '¡Jajaja! ¿Eso es todo lo que tienes? 😂',
    'Parece que hoy no es tu día... ni de lejos. 🎩',
    '¡Qué pena! Necesitas practicar MÁS. Mucho más. 😏',
    '¿Seguro que sabes jugar? Lo dudo mucho. 🤡',
    'Mi abuela juega mejor que tú, y lleva 10 años dormida.',
    '¡Otra para mí! Gracias por tu generosa donación. 💸',
    'Así se hace... ¡perder con estilo! 🎭',
  ];

  static const List<String> _badDecisionQuotes = [
    '¿¿¿Qué??? ¡La estrategia básica existe por algo! 🤦',
    '¡Eso fue un ERROR matemático! Usa el botón de ayuda. 📊',
    'Los matemáticos de MIT están llorando ahora mismo. 😭',
    '¡Incorrecto! Así es como el casino te roba. 🏦',
    'Esa decisión tiene un EV tan negativo que me duele verla. 💀',
    '¿Estás contando con los dedos de los pies? 🦶',
  ];

  static const List<String> _winQuotes = [
    'Suerte de principiante... Por ahora. 😒',
    'Una victoria no te convierte en experto. 🤷',
    'Bien... pero no te emociones demasiado pronto.',
    'Vale, esta vez te salió bien. ¡LA PRÓXIMA ES MÍA! 😤',
  ];

  static const List<String> _blackjackQuotes = [
    '¡BLACKJACK! Menuda suerte... 😤',
    'Imposible... ¡Blackjack! Esta vez ganaste. 🃏',
    '¡Un Blackjack! El único que sé reconocer. Buen trabajo.',
  ];

  static const List<String> _bettingQuotes = [
    '¿Cuánto te atreves a apostar? 😈',
    '¡Haz tu apuesta, campeón! (si es que eres uno)',
    'El casino siempre gana... pero tú inténtalo. 🎰',
    '¿Listo para perder? Digo, ¿para jugar? 😏',
  ];

  void _setDealerComment(String comment) {
    _dealerComment = comment;
    _dealerAnimating = true;
    Future.delayed(const Duration(milliseconds: 3000), () {
      _dealerAnimating = false;
      notifyListeners();
    });
    notifyListeners();
  }

  void _randomComment(List<String> pool) {
    final idx = DateTime.now().millisecondsSinceEpoch % pool.length;
    _setDealerComment(pool[idx]);
  }

  // ─── Action tracking ──────────────────────────────────────────────────────
  List<String> _actionsTaken = [];
  List<String> _optimalActions = [];

  // ─── Session ──────────────────────────────────────────────────────────────
  late SessionStats _session;
  SessionStats get session => _session;

  // ─── AI Advice ────────────────────────────────────────────────────────────
  AiAdvice? _currentAdvice;
  AiAdvice? get currentAdvice => _currentAdvice;
  bool _showAdvice = false;
  bool get showAdvice => _showAdvice;

  // ─── Result display ───────────────────────────────────────────────────────
  double _lastHandResult = 0;
  double get lastHandResult => _lastHandResult;

  // ─── Reshuffle notification ───────────────────────────────────────────────
  bool _showReshuffleMessage = false;
  bool get showReshuffleMessage => _showReshuffleMessage;

  GameProvider() {
    _session = SessionStats(startingBankroll: kStartingBankroll);
    _randomComment(_bettingQuotes);
  }

  // ─── Start hand ──────────────────────────────────────────────────────────
  void startHand() {
    if (_betting.totalBet > _bankroll) {
      _setDealerComment('¡No tienes suficiente saldo! 💸');
      return;
    }
    if (_betting.currentBet < kMinBet) {
      _setDealerComment('La apuesta mínima es \$${kMinBet.toInt()}');
      return;
    }

    // Deduct bets
    _bankroll -= _betting.totalBet;

    _phase = GamePhase.dealing;
    _actionsTaken = [];
    _optimalActions = [];
    _insuranceTaken = false;
    _insuranceOffered = false;
    _showAdvice = false;
    _currentAdvice = null;
    _dealerHasBlackjack = false;

    // Check for reshuffle
    if (_engine.shoeNeedsReshuffle) {
      _engine.reshuffleIfNeeded();
      _showReshuffleMessage = true;
      Future.delayed(const Duration(seconds: 2), () {
        _showReshuffleMessage = false;
        notifyListeners();
      });
    }

    final dealt = _engine.dealInitialHand(_betting);
    _playerHands = dealt.playerHands;
    _dealerCards = dealt.dealerCards;
    _activeHandIndex = 0;

    // Evaluate side bets
    if (_playerHands.isNotEmpty) {
      _engine.evaluateSideBets(_playerHands[0], _dealerCards);
    }

    // Check for insurance
    if (dealerUpcard?.isAce == true) {
      _phase = GamePhase.playerInsurance;
      _insuranceOffered = true;
      _setDealerComment('¿Seguro? El As no promete nada bueno para ti... 😈');
      notifyListeners();
      return;
    }

    _checkForBlackjacks();
    notifyListeners();
  }

  void takeInsurance() {
    final insuranceCost = _betting.currentBet / 2;
    if (_bankroll < insuranceCost) return;
    _bankroll -= insuranceCost;
    _insuranceTaken = true;
    _continueAfterInsurance();
  }

  void declineInsurance() {
    _insuranceTaken = false;
    _continueAfterInsurance();
  }

  void _continueAfterInsurance() {
    _insuranceOffered = false;
    _checkForBlackjacks();
    notifyListeners();
  }

  void _checkForBlackjacks() {
    // Peek at hole card
    final dealerBJ = HandEvaluator.isBlackjack(_dealerCards.map((c) {
          return CardModel(c.suit, c.rank, isFaceUp: true);
        }).toList());

    _dealerHasBlackjack = dealerBJ;

    if (dealerBJ) {
      // Reveal hole card
      _dealerCards[1].isFaceUp = true;
      _engine.counter.countCard(_dealerCards[1]);

      if (_insuranceTaken) {
        _bankroll += _betting.currentBet * 1.5; // insurance pays 2:1 on cost
      }

      // Settle all hands immediately
      _resolveAllHands();
      return;
    }

    if (_playerHands.isNotEmpty && _playerHands[0].isBlackjack) {
      _setDealerComment(_blackjackQuotes[0]);
      _resolveAllHands();
      return;
    }

    _phase = GamePhase.playerTurn;
    _setDealerComment('Tu turno... no lo arruines. 🃏');
  }

  // ─── Player actions ───────────────────────────────────────────────────────
  void hit() => _performAction('H', () {
        _engine.hit(activeHand!);
        if (activeHand!.isBust) {
          _setDealerComment(_lossQuotes[DateTime.now().millisecond % _lossQuotes.length]);
          _advanceHand();
        }
      });

  void stand() => _performAction('S', () {
        _advanceHand();
      });

  void doubleDown() {
    if (!canDouble) return;
    _bankroll -= _betting.currentBet; // extra bet
    _performAction('D', () {
      _engine.doubleDown(activeHand!);
      _advanceHand();
    });
  }

  void split() {
    if (!canSplit) return;
    _bankroll -= _betting.currentBet; // extra bet for second hand
    final newHands = _engine.split(activeHand!, _betting.currentBet);
    _playerHands.replaceRange(_activeHandIndex, _activeHandIndex + 1, newHands);
    _actionsTaken.add('P');
    notifyListeners();
  }

  void surrenderHand() {
    if (!canSurrender) return;
    _performAction('R', () {
      _engine.surrender(activeHand!);
      _bankroll += activeHand!.bet / 2; // return half bet
      activeHand!.bet /= 2;
      _advanceHand();
    });
  }

  void _performAction(String actionCode, VoidCallback apply) {
    if (activeHand == null || _phase != GamePhase.playerTurn) return;

    final optAction = _getOptimalAction();
    _actionsTaken.add(actionCode);
    _optimalActions.add(optAction);

    final isCorrect = actionCode == optAction;
    if (!isCorrect) {
      _randomComment(_badDecisionQuotes);
    }

    apply();
    notifyListeners();
  }

  String _getOptimalAction() {
    if (activeHand == null || dealerUpcard == null) return 'H';
    return BasicStrategy.getOptimalAction(
      hand: activeHand!,
      dealerUpcard: dealerUpcard!.value,
      canDouble: canDouble,
      canSplit: canSplit,
      canSurrender: canSurrender,
    );
  }

  void _advanceHand() {
    final nextIndex = _activeHandIndex + 1;
    if (nextIndex < _playerHands.length) {
      _activeHandIndex = nextIndex;
    } else {
      _playDealer();
    }
  }

  // ─── Dealer plays ─────────────────────────────────────────────────────────
  void _playDealer() {
    _phase = GamePhase.dealerTurn;
    _dealerCards = _engine.playDealer(_dealerCards);
    _resolveAllHands();
  }

  // ─── Resolve ──────────────────────────────────────────────────────────────
  void _resolveAllHands() {
    _phase = GamePhase.resolving;
    double totalNet = 0;

    for (final hand in _playerHands) {
      final net = _engine.resolveHand(
        playerHand: hand,
        dealerCards: _dealerCards,
        dealerHasBlackjack: _dealerHasBlackjack,
      );
      totalNet += net;
      _bankroll += net + (hand.isSurrendered ? 0 : hand.bet);

      // Side bet payouts
      final sidePay = _engine.resolveSideBets(hand);
      totalNet += sidePay;
      _bankroll += sidePay;
      // Return side bet stakes that were already deducted
      for (final sb in hand.sideBets) {
        // stake already deducted at start; payout is the profit
      }
    }

    _lastHandResult = totalNet;

    // Record in session
    final firstHand = _playerHands.isNotEmpty ? _playerHands[0] : null;
    final allCorrect = _actionsTaken.isNotEmpty &&
        List.generate(_actionsTaken.length, (i) {
          return i < _optimalActions.length &&
              _actionsTaken[i] == _optimalActions[i];
        }).every((c) => c);

    if (firstHand != null) {
      _session.addHand(HandRecord(
        timestamp: DateTime.now(),
        playerCards: firstHand.cards.map((c) => c.toString()).toList(),
        dealerCards: _dealerCards.map((c) => c.toString()).toList(),
        bet: _betting.currentBet,
        netResult: totalNet,
        actionsToken: List.from(_actionsTaken),
        optimalActions: List.from(_optimalActions),
        followedStrategy: allCorrect || _actionsTaken.isEmpty,
        runningCount: _engine.counter.runningCount,
        trueCount: _engine.counter.trueCount,
      ));
    }

    _session.currentBankroll = _bankroll;

    if (totalNet > 0) {
      _randomComment(_winQuotes);
    } else if (totalNet < 0) {
      _randomComment(_lossQuotes);
    } else {
      _setDealerComment('Empate... al menos no perdiste. Esta vez. 😑');
    }

    _phase = GamePhase.result;

    // Auto-return to betting after a pause
    Future.delayed(const Duration(milliseconds: 2500), () {
      _phase = GamePhase.betting;
      _betting = BettingState(currentBet: _betting.currentBet);
      _showAdvice = false;
      _randomComment(_bettingQuotes);
      notifyListeners();
    });

    notifyListeners();
  }

  // ─── AI Advisor ───────────────────────────────────────────────────────────
  void requestAdvice() {
    if (activeHand == null || dealerUpcard == null) return;
    _currentAdvice = _engine.getAdvice(
      hand: activeHand!,
      dealerUpcard: dealerUpcard!.value,
      canDouble: canDouble,
      canSplit: canSplit,
      canSurrender: canSurrender,
      insuranceAvailable: _insuranceOffered,
    );
    _showAdvice = true;
    notifyListeners();
  }

  void dismissAdvice() {
    _showAdvice = false;
    notifyListeners();
  }

  // ─── Capability checks ────────────────────────────────────────────────────
  bool get canDouble =>
      activeHand != null &&
      activeHand!.cards.length == 2 &&
      !activeHand!.isDoubled &&
      _bankroll >= _betting.currentBet;

  bool get canSplit =>
      activeHand != null &&
      activeHand!.isPair &&
      activeHand!.cards.length == 2 &&
      !activeHand!.isSplitAce &&
      _bankroll >= _betting.currentBet;

  bool get canSurrender =>
      activeHand != null &&
      activeHand!.cards.length == 2 &&
      _activeHandIndex == 0 &&
      _playerHands.length == 1;

  // ─── Counter getters ─────────────────────────────────────────────────────
  int get runningCount => _engine.counter.runningCount;
  double get trueCount => _engine.counter.trueCount;
  double get decksRemaining => _engine.counter.decksRemaining;
  String get countAdvice => _engine.counter.countAdvice;
}
