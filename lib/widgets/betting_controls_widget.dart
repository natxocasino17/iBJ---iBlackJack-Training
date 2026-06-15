import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';

class BettingControlsWidget extends StatelessWidget {
  const BettingControlsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final bet = provider.betting.currentBet;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Current bet display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CartoonTheme.tableGold, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('APUESTA: ', style: CartoonTheme.cartoonLabel(size: 13, color: CartoonTheme.tableGold)),
              Text('\$${bet.toStringAsFixed(0)}',
                  style: CartoonTheme.cartoonTitle(size: 22, color: CartoonTheme.tableGold)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Chip row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ChipButton(value: 1, color: CartoonTheme.chipRed),
            _ChipButton(value: 5, color: CartoonTheme.chipBlue),
            _ChipButton(value: 10, color: CartoonTheme.chipGreen),
            _ChipButton(value: 25, color: CartoonTheme.chipBlack),
            _ChipButton(value: 50, color: CartoonTheme.chipPurple),
            _ChipButton(value: 100, color: CartoonTheme.chipYellow),
          ],
        ),
        const SizedBox(height: 8),
        // Clear bet button
        GestureDetector(
          onTap: provider.clearBet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white38, width: 1.5),
            ),
            child: Text('Borrar', style: CartoonTheme.cartoonLabel(size: 12, color: Colors.white70)),
          ),
        ),
      ],
    );
  }
}

class _ChipButton extends StatelessWidget {
  final double value;
  final Color color;

  const _ChipButton({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GameProvider>();
    return GestureDetector(
      onTap: () => provider.addChip(value),
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: CartoonTheme.chipDecoration(color),
        child: Center(
          child: Text(
            value >= 100 ? '${value.toInt()}' : '\$${value.toInt()}',
            style: TextStyle(
              fontSize: value >= 100 ? 9 : 11,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [
                Shadow(color: Colors.black.withOpacity(0.6), offset: const Offset(1, 1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
