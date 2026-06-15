import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';

class SideBetWidget extends StatelessWidget {
  const SideBetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final pp = provider.betting.perfectPairsBet;
    final tp = provider.betting.twentyOnePlusThreeBet;

    return Row(
      children: [
        Expanded(
          child: _SideBetButton(
            label: 'PARES\nPERFECTOS',
            amount: pp,
            color: const Color(0xFFE91E63),
            onAdd: () => provider.setPerfectPairsBet((pp ?? 0) + 5),
            onClear: () => provider.setPerfectPairsBet(null),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SideBetButton(
            label: '21 + 3',
            amount: tp,
            color: const Color(0xFF009688),
            onAdd: () => provider.setTwentyOneBet((tp ?? 0) + 5),
            onClear: () => provider.setTwentyOneBet(null),
          ),
        ),
      ],
    );
  }
}

class _SideBetButton extends StatelessWidget {
  final String label;
  final double? amount;
  final Color color;
  final VoidCallback onAdd;
  final VoidCallback onClear;

  const _SideBetButton({
    required this.label,
    required this.amount,
    required this.color,
    required this.onAdd,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = amount != null && amount! > 0;
    return GestureDetector(
      onTap: onAdd,
      onLongPress: isActive ? onClear : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.25) : Colors.black26,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? color : Colors.white24,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: CartoonTheme.cartoonLabel(
                size: 10,
                color: isActive ? color : Colors.white54,
              ),
            ),
            if (isActive) ...[
              const SizedBox(height: 2),
              Text(
                '\$${amount!.toStringAsFixed(0)}',
                style: CartoonTheme.cartoonTitle(size: 14, color: color),
              ),
            ] else
              Text('+\$5', style: CartoonTheme.cartoonLabel(size: 10, color: Colors.white38)),
          ],
        ),
      ),
    );
  }
}
