import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../models/hand_model.dart';
import '../theme/cartoon_theme.dart';
import 'playing_card_widget.dart';

class HandDisplayWidget extends StatelessWidget {
  final List<CardModel> cards;
  final bool isDealer;
  final bool isActive;
  final HandResult? result;
  final double cardWidth;
  final double cardHeight;

  const HandDisplayWidget({
    super.key,
    required this.cards,
    this.isDealer = false,
    this.isActive = false,
    this.result,
    this.cardWidth = 54,
    this.cardHeight = 76,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (result != null) _buildResultBadge(),
        SizedBox(
          height: cardHeight + 8,
          child: _buildCardRow(),
        ),
        if (!isDealer) _buildHandValue(),
      ],
    );
  }

  Widget _buildCardRow() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      itemBuilder: (ctx, i) {
        return Padding(
          padding: EdgeInsets.only(left: i == 0 ? 0 : -20),
          child: Transform.rotate(
            angle: (i - cards.length / 2) * 0.04,
            child: PlayingCardWidget(
              card: cards[i],
              width: cardWidth,
              height: cardHeight,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandValue() {
    final value = HandEvaluatorHelper.calculate(cards);
    final isSoftHand = HandEvaluatorHelper.isSoft(cards);
    final displayValue = isSoftHand
        ? '${HandEvaluatorHelper.calculateHard(cards)}/$value'
        : '$value';

    Color valueColor = Colors.white;
    if (value > 21) valueColor = CartoonTheme.negativeRed;
    if (value == 21) valueColor = CartoonTheme.tableGold;
    if (value == 21 && cards.length == 2) valueColor = CartoonTheme.tableGoldLight;

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isActive
            ? CartoonTheme.tableGold.withOpacity(0.2)
            : Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(color: CartoonTheme.tableGold, width: 1.5)
            : null,
      ),
      child: Text(
        displayValue,
        style: CartoonTheme.cartoonBody(size: 16, color: valueColor),
      ),
    );
  }

  Widget _buildResultBadge() {
    String label;
    Color color;

    switch (result) {
      case HandResult.playerBlackjack:
        label = '🃏 BLACKJACK!';
        color = CartoonTheme.tableGold;
        break;
      case HandResult.playerWin:
        label = '✅ GANAS';
        color = CartoonTheme.positiveGreen;
        break;
      case HandResult.push:
        label = '🤝 EMPATE';
        color = CartoonTheme.neutralGray;
        break;
      case HandResult.dealerWin:
        label = '❌ PIERDES';
        color = CartoonTheme.negativeRed;
        break;
      case HandResult.playerSurrender:
        label = '🏳️ RENDICIÓN';
        color = CartoonTheme.neutralGray;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: CartoonTheme.cartoonShadow(color: Colors.black, offset: 2),
      ),
      child: Text(
        label,
        style: CartoonTheme.cartoonLabel(size: 14, color: Colors.white),
      ),
    );
  }
}

// Local helper to avoid circular imports
class HandEvaluatorHelper {
  static int calculate(List<CardModel> cards) {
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

  static int calculateHard(List<CardModel> cards) {
    int total = 0;
    for (final card in cards) {
      if (!card.isFaceUp) continue;
      total += card.isAce ? 1 : card.value;
    }
    return total;
  }

  static bool isSoft(List<CardModel> cards) {
    int total = 0;
    int aceCount = 0;
    for (final card in cards) {
      if (!card.isFaceUp) continue;
      if (card.isAce) { aceCount++; total += 11; }
      else { total += card.value; }
    }
    while (total > 21 && aceCount > 0) { total -= 10; aceCount--; }
    return aceCount > 0 && total <= 21;
  }
}
