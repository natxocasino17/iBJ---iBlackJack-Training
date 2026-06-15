import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../theme/cartoon_theme.dart';

class PlayingCardWidget extends StatelessWidget {
  final CardModel card;
  final double width;
  final double height;
  final bool mini;

  const PlayingCardWidget({
    super.key,
    required this.card,
    this.width = 60,
    this.height = 84,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: card.isFaceUp ? CartoonTheme.cardWhite : const Color(0xFF1A237E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CartoonTheme.cardOutline, width: 2.5),
        boxShadow: CartoonTheme.cardShadow(),
      ),
      child: card.isFaceUp ? _buildFront() : _buildBack(),
    );
  }

  Widget _buildFront() {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rankSuit(card.rankDisplay, card.suitSymbol, card.isRed, mini ? 10 : 13),
          const Spacer(),
          Center(
            child: Text(
              card.suitSymbol,
              style: TextStyle(
                fontSize: mini ? 16 : 26,
                color: card.isRed ? CartoonTheme.cardRed : CartoonTheme.cardBlack,
              ),
            ),
          ),
          const Spacer(),
          Transform.rotate(
            angle: 3.14159,
            child: _rankSuit(card.rankDisplay, card.suitSymbol, card.isRed, mini ? 10 : 13),
          ),
        ],
      ),
    );
  }

  Widget _rankSuit(String rank, String suit, bool isRed, double size) {
    return Column(
      children: [
        Text(
          rank,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            color: isRed ? CartoonTheme.cardRed : CartoonTheme.cardBlack,
            height: 1.0,
          ),
        ),
        Text(
          suit,
          style: TextStyle(
            fontSize: size - 2,
            color: isRed ? CartoonTheme.cardRed : CartoonTheme.cardBlack,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildBack() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFF1A237E)],
        ),
      ),
      child: CustomPaint(painter: _CardBackPainter()),
    );
  }
}

class _CardBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const spacing = 8.0;
    for (double x = spacing; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
