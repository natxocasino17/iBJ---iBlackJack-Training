import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/session_record.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';
import '../engine/basic_strategy.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final session = provider.session;

    return Container(
      decoration: CartoonTheme.feltDecoration(),
      child: SafeArea(
        child: Column(
          children: [
            _Header(),
            _StatsBar(session: session),
            const Divider(color: Colors.white12),
            Expanded(
              child: session.hands.isEmpty
                  ? _EmptyState()
                  : _HandsList(hands: session.hands),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.history, color: CartoonTheme.tableGold, size: 28),
          const SizedBox(width: 10),
          Text('HISTORIAL', style: CartoonTheme.cartoonTitle(size: 24, color: CartoonTheme.tableGold)),
          const Spacer(),
          // Accuracy indicator
          Consumer<GameProvider>(
            builder: (_, p, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _accuracyColor(p.session.strategyAccuracy).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _accuracyColor(p.session.strategyAccuracy),
                  width: 2,
                ),
              ),
              child: Text(
                '${p.session.strategyAccuracy.toStringAsFixed(0)}% ✓',
                style: CartoonTheme.cartoonLabel(
                    size: 13,
                    color: _accuracyColor(p.session.strategyAccuracy)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _accuracyColor(double pct) {
    if (pct >= 90) return CartoonTheme.positiveGreen;
    if (pct >= 70) return CartoonTheme.tableGold;
    return CartoonTheme.negativeRed;
  }
}

class _StatsBar extends StatelessWidget {
  final SessionStats session;
  const _StatsBar({required this.session});

  @override
  Widget build(BuildContext context) {
    final netColor = session.netProfit >= 0
        ? CartoonTheme.positiveGreen
        : CartoonTheme.negativeRed;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem('Manos', '${session.totalHands}', Colors.white),
          _StatItem('Errores', '${session.errorsCount}', CartoonTheme.negativeRed),
          _StatItem('Correctas', '${session.correctCount}', CartoonTheme.positiveGreen),
          _StatItem(
            'Resultado',
            '${session.netProfit >= 0 ? "+" : ""}\$${session.netProfit.toStringAsFixed(0)}',
            netColor,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: CartoonTheme.cartoonLabel(size: 10, color: Colors.white54)),
        const SizedBox(height: 2),
        Text(value, style: CartoonTheme.cartoonTitle(size: 18, color: color)),
      ],
    );
  }
}

class _HandsList extends StatelessWidget {
  final List<HandRecord> hands;
  const _HandsList({required this.hands});

  @override
  Widget build(BuildContext context) {
    // Show most recent first
    final reversed = hands.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: reversed.length,
      itemBuilder: (_, i) => _HandCard(record: reversed[i], index: hands.length - i),
    );
  }
}

class _HandCard extends StatelessWidget {
  final HandRecord record;
  final int index;
  const _HandCard({required this.record, required this.index});

  @override
  Widget build(BuildContext context) {
    final isError = record.wasError;
    final netColor = record.netResult > 0
        ? CartoonTheme.positiveGreen
        : record.netResult < 0
            ? CartoonTheme.negativeRed
            : CartoonTheme.neutralGray;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isError
            ? CartoonTheme.negativeRed.withOpacity(0.08)
            : Colors.black26,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isError ? CartoonTheme.negativeRed.withOpacity(0.4) : Colors.white12,
          width: 1.5,
        ),
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: isError
              ? CartoonTheme.negativeRed.withOpacity(0.3)
              : CartoonTheme.positiveGreen.withOpacity(0.3),
          child: Text(
            '$index',
            style: CartoonTheme.cartoonLabel(
              size: 12,
              color: isError ? CartoonTheme.negativeRed : CartoonTheme.positiveGreen,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              record.playerCards.join(' '),
              style: CartoonTheme.cartoonBody(size: 13),
            ),
            const Text('  vs  ', style: TextStyle(color: Colors.white38, fontSize: 11)),
            Text(
              record.dealerCards.isNotEmpty ? record.dealerCards[0] : '?',
              style: CartoonTheme.cartoonBody(size: 13),
            ),
          ],
        ),
        trailing: Text(
          '${record.netResult >= 0 ? "+" : ""}\$${record.netResult.toStringAsFixed(0)}',
          style: CartoonTheme.cartoonTitle(size: 16, color: netColor),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: Colors.white12),
                _DetailRow(
                  'Apuesta',
                  '\$${record.bet.toStringAsFixed(0)}',
                  Colors.white70,
                ),
                _DetailRow(
                  'Conteo RC/TC',
                  '${record.runningCount} / ${record.trueCount.toStringAsFixed(1)}',
                  Colors.white70,
                ),
                if (record.actionsToken.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Tus acciones:',
                      style: CartoonTheme.cartoonLabel(size: 11, color: Colors.white54)),
                  const SizedBox(height: 4),
                  _ActionsComparison(
                    taken: record.actionsToken,
                    optimal: record.optimalActions,
                  ),
                ],
                if (isError) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: CartoonTheme.negativeRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: CartoonTheme.negativeRed.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber,
                            color: CartoonTheme.warningOrange, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Error de estrategia detectado. Revisa la tabla de Estrategia Básica.',
                            style: CartoonTheme.cartoonBody(
                                size: 11, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _DetailRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: CartoonTheme.cartoonLabel(size: 12, color: Colors.white54)),
          Text(value, style: CartoonTheme.cartoonBody(size: 12, color: color)),
        ],
      ),
    );
  }
}

class _ActionsComparison extends StatelessWidget {
  final List<String> taken;
  final List<String> optimal;
  const _ActionsComparison({required this.taken, required this.optimal});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: List.generate(taken.length, (i) {
        final mine = taken[i];
        final best = i < optimal.length ? optimal[i] : mine;
        final correct = mine == best;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: correct
                ? CartoonTheme.positiveGreen.withOpacity(0.2)
                : CartoonTheme.negativeRed.withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: correct
                  ? CartoonTheme.positiveGreen
                  : CartoonTheme.negativeRed,
              width: 1.5,
            ),
          ),
          child: Text(
            correct
                ? BasicStrategy.actionName(mine)
                : '${BasicStrategy.actionName(mine)} → ${BasicStrategy.actionName(best)}',
            style: CartoonTheme.cartoonLabel(
              size: 10,
              color: correct ? CartoonTheme.positiveGreen : CartoonTheme.negativeRed,
            ),
          ),
        );
      }),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🃏', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            '¡Aún no hay manos!',
            style: CartoonTheme.cartoonTitle(size: 22, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            'Ve a la Mesa y empieza a jugar\npara ver tu historial aquí.',
            textAlign: TextAlign.center,
            style: CartoonTheme.cartoonBody(size: 14, color: Colors.white38),
          ),
        ],
      ),
    );
  }
}
