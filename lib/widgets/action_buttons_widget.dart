import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';

class ActionButtonsWidget extends StatelessWidget {
  const ActionButtonsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    if (provider.phase == GamePhase.playerInsurance) {
      return _buildInsuranceButtons(context, provider);
    }

    if (provider.phase != GamePhase.playerTurn) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _ActionButton(label: 'HIT', color: CartoonTheme.buttonHit, onTap: provider.hit)),
            const SizedBox(width: 8),
            Expanded(child: _ActionButton(label: 'STAND', color: CartoonTheme.buttonStand, onTap: provider.stand)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: 'DOBLAR',
                color: CartoonTheme.buttonDouble,
                onTap: provider.canDouble ? provider.doubleDown : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionButton(
                label: 'DIVIDIR',
                color: CartoonTheme.buttonSplit,
                onTap: provider.canSplit ? provider.split : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionButton(
                label: 'REND.',
                color: CartoonTheme.buttonSurrender,
                onTap: provider.canSurrender ? provider.surrenderHand : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsuranceButtons(BuildContext context, GameProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'SEGURO (+\$${(provider.betting.currentBet / 2).toStringAsFixed(0)})',
            color: CartoonTheme.buttonInsurance,
            onTap: provider.takeInsurance,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ActionButton(
            label: 'NO SEGURO',
            color: CartoonTheme.buttonStand,
            onTap: provider.declineInsurance,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDisabled = onTap == null;
    final effectiveColor = isDisabled ? Colors.grey.shade700 : color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: effectiveColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 2.5),
          boxShadow: isDisabled ? [] : CartoonTheme.buttonShadow(effectiveColor),
        ),
        child: Center(
          child: Text(
            label,
            style: CartoonTheme.cartoonLabel(
              size: 13,
              color: isDisabled ? Colors.white38 : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
