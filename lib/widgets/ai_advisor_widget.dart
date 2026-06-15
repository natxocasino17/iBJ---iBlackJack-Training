import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';
import '../engine/basic_strategy.dart';

class AiAdvisorButton extends StatelessWidget {
  const AiAdvisorButton({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final isVisible = provider.phase == GamePhase.playerTurn ||
        provider.phase == GamePhase.playerInsurance;

    if (!isVisible) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        provider.requestAdvice();
        _showAdviceSheet(context, provider);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CartoonTheme.deviationPurple,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: CartoonTheme.cartoonShadow(color: CartoonTheme.deviationPurple, offset: 3),
        ),
        child: const Icon(Icons.psychology, color: Colors.white, size: 26),
      ),
    );
  }

  void _showAdviceSheet(BuildContext context, GameProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const _AdvicePanel(),
      ),
    );
  }
}

class _AdvicePanel extends StatelessWidget {
  const _AdvicePanel();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final advice = provider.currentAdvice;

    if (advice == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final actionColor = _actionColor(advice.action);

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CartoonTheme.feltGreenDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: advice.isDeviation ? CartoonTheme.deviationPurple : CartoonTheme.tableGold,
          width: 3,
        ),
        boxShadow: CartoonTheme.cartoonShadow(offset: 4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.psychology, color: CartoonTheme.deviationPurple, size: 24),
              const SizedBox(width: 8),
              Text(
                advice.isDeviation ? 'DESVIACIÓN I18/FAB4' : 'ESTRATEGIA BÁSICA',
                style: CartoonTheme.cartoonTitle(
                  size: 16,
                  color: advice.isDeviation ? CartoonTheme.deviationPurple : CartoonTheme.tableGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Recommended action
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: actionColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: actionColor, width: 2.5),
            ),
            child: Column(
              children: [
                Text('ACCIÓN ÓPTIMA',
                    style: CartoonTheme.cartoonLabel(size: 12, color: Colors.white70)),
                const SizedBox(height: 4),
                Text(
                  BasicStrategy.actionName(advice.action),
                  style: CartoonTheme.cartoonTitle(size: 26, color: actionColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Explanation
          Text(
            advice.explanation,
            style: CartoonTheme.cartoonBody(size: 14, color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 14),

          // Count info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _CountStat('RC', '${advice.runningCount}', _countColor(advice.runningCount.toDouble())),
                _CountStat('TC', advice.trueCount.toStringAsFixed(1), _countColor(advice.trueCount)),
                _CountStat('Mazos', provider.decksRemaining.toStringAsFixed(1), Colors.white70),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text('Cerrar',
                    textAlign: TextAlign.center,
                    style: CartoonTheme.cartoonLabel(size: 14, color: Colors.white70)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _actionColor(String action) {
    switch (action) {
      case 'H': return CartoonTheme.buttonHit;
      case 'S': return CartoonTheme.buttonStand;
      case 'D': return CartoonTheme.buttonDouble;
      case 'P': return CartoonTheme.buttonSplit;
      case 'R': return CartoonTheme.buttonSurrender;
      default: return CartoonTheme.tableGold;
    }
  }

  Color _countColor(double tc) {
    if (tc >= 3) return CartoonTheme.positiveGreen;
    if (tc <= -2) return CartoonTheme.negativeRed;
    return Colors.white70;
  }
}

class _CountStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CountStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: CartoonTheme.cartoonLabel(size: 11, color: Colors.white54)),
        Text(value, style: CartoonTheme.cartoonTitle(size: 18, color: color)),
      ],
    );
  }
}
