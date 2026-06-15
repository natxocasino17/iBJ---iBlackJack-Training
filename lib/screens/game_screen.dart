import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../models/hand_model.dart';
import '../providers/game_provider.dart';
import '../theme/cartoon_theme.dart';
import '../widgets/dealer_character_widget.dart';
import '../widgets/hand_display_widget.dart';
import '../widgets/betting_controls_widget.dart';
import '../widgets/action_buttons_widget.dart';
import '../widgets/ai_advisor_widget.dart';
import '../widgets/side_bet_widget.dart';
import '../widgets/playing_card_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: _GameBody(),
    );
  }
}

class _GameBody extends StatelessWidget {
  const _GameBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final phase = provider.phase;

    return Container(
      decoration: CartoonTheme.feltDecoration(),
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // ── TOP: Dealer zone (≈30%) ──────────────────────────────
                _DealerZone(),

                // ── MIDDLE: Table zone (≈40%) ────────────────────────────
                Expanded(child: _TableZone()),

                // ── BOTTOM: Player zone (≈30%) ───────────────────────────
                _PlayerZone(),
              ],
            ),

            // Floating AI advisor button
            Positioned(
              right: 16,
              bottom: 180,
              child: const AiAdvisorButton(),
            ),

            // Reshuffle banner
            if (provider.showReshuffleMessage)
              _ReshuffleBanner(),

            // Result overlay
            if (phase == GamePhase.result)
              _ResultOverlay(result: provider.lastHandResult),
          ],
        ),
      ),
    );
  }
}

class _DealerZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dealer character + speech bubble
          Expanded(
            flex: 2,
            child: DealerCharacterWidget(
              comment: provider.dealerComment,
              isAnimating: provider.dealerAnimating,
            ),
          ),
          const SizedBox(width: 8),
          // Dealer cards
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('CRUPIER',
                    style: CartoonTheme.cartoonLabel(size: 11, color: Colors.white54)),
                const SizedBox(height: 4),
                if (provider.dealerCards.isNotEmpty)
                  HandDisplayWidget(
                    cards: provider.dealerCards,
                    isDealer: true,
                    cardWidth: 50,
                    cardHeight: 70,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: CartoonTheme.tableDecoration(),
      child: Column(
        children: [
          // Count bar
          _CountBar(),

          const Divider(color: Colors.white12, height: 1),

          // Bankroll
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_balance_wallet,
                    color: CartoonTheme.tableGold, size: 18),
                const SizedBox(width: 6),
                Text(
                  '\$${provider.bankroll.toStringAsFixed(0)}',
                  style: CartoonTheme.cartoonTitle(
                      size: 20, color: CartoonTheme.tableGold),
                ),
                if (provider.bankroll <= 0) ...[
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: provider.reloadBankroll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: CartoonTheme.positiveGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Text('RECARGAR',
                          style: CartoonTheme.cartoonLabel(size: 11)),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Divider(color: Colors.white12, height: 1),

          // Main content area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: provider.phase == GamePhase.betting ||
                      provider.phase == GamePhase.result
                  ? _BettingContent()
                  : _GameContent(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final tc = provider.trueCount;
    final rc = provider.runningCount;

    Color tcColor;
    if (tc >= 3) tcColor = CartoonTheme.positiveGreen;
    else if (tc <= -2) tcColor = CartoonTheme.negativeRed;
    else tcColor = Colors.white70;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _InfoPill('RC', '$rc', tcColor),
          _InfoPill('TC', tc.toStringAsFixed(1), tcColor),
          _InfoPill('Mazos', provider.decksRemaining.toStringAsFixed(1), Colors.white70),
          _InfoPill('Sesión', '${provider.session.totalHands}', Colors.white70),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: CartoonTheme.cartoonLabel(size: 9, color: Colors.white38)),
        Text(value, style: CartoonTheme.cartoonBody(size: 13, color: color)),
      ],
    );
  }
}

class _BettingContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Side bets
        const SideBetWidget(),
        const SizedBox(height: 8),
        // Bet controls
        const BettingControlsWidget(),
        const SizedBox(height: 12),
        // Deal button
        GestureDetector(
          onTap: provider.bankroll > 0 ? provider.startHand : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [CartoonTheme.tableGoldLight, CartoonTheme.tableGold],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: CartoonTheme.buttonShadow(CartoonTheme.tableGold),
            ),
            child: Text(
              'REPARTIR 🃏',
              textAlign: TextAlign.center,
              style: CartoonTheme.cartoonTitle(size: 22, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}

class _GameContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Player hands display
        if (provider.playerHands.length > 1)
          _MultiHandDisplay(provider: provider)
        else if (provider.playerHands.isNotEmpty)
          HandDisplayWidget(
            cards: provider.activeHand?.cards ?? [],
            isActive: true,
            result: provider.phase == GamePhase.result
                ? provider.activeHand?.result
                : null,
            cardWidth: 58,
            cardHeight: 82,
          ),

        const SizedBox(height: 8),

        // Side bet results
        if (provider.phase == GamePhase.result &&
            provider.playerHands.isNotEmpty &&
            provider.playerHands[0].sideBets.isNotEmpty)
          _SideBetResults(provider: provider),
      ],
    );
  }
}

class _MultiHandDisplay extends StatelessWidget {
  final GameProvider provider;
  const _MultiHandDisplay({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(provider.playerHands.length, (i) {
        final hand = provider.playerHands[i];
        final isActive = i == provider.activeHandIndex &&
            provider.phase == GamePhase.playerTurn;
        return Container(
          decoration: isActive
              ? BoxDecoration(
                  border: Border.all(color: CartoonTheme.tableGold, width: 2),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: HandDisplayWidget(
            cards: hand.cards,
            isActive: isActive,
            result: provider.phase == GamePhase.result ? hand.result : null,
            cardWidth: 46,
            cardHeight: 64,
          ),
        );
      }),
    );
  }
}

class _SideBetResults extends StatelessWidget {
  final GameProvider provider;
  const _SideBetResults({required this.provider});

  @override
  Widget build(BuildContext context) {
    final bets = provider.playerHands[0].sideBets;
    return Wrap(
      spacing: 8,
      children: bets.map((sb) {
        final won = sb.result == HandResult.playerWin || sb.result == HandResult.playerBlackjack;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: won
                ? CartoonTheme.positiveGreen.withOpacity(0.2)
                : CartoonTheme.negativeRed.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: won ? CartoonTheme.positiveGreen : CartoonTheme.negativeRed,
              width: 1.5,
            ),
          ),
          child: Text(
            won
                ? '+\$${sb.payout?.toStringAsFixed(0)}'
                : '-\$${sb.amount.toStringAsFixed(0)}',
            style: CartoonTheme.cartoonLabel(
              size: 12,
              color: won ? CartoonTheme.positiveGreen : CartoonTheme.negativeRed,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PlayerZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          // Action buttons or deal button area handled in table zone
          const ActionButtonsWidget(),
          const SizedBox(height: 8),
          // Player arms (1st person view)
          const Expanded(child: _PlayerArmsView()),
        ],
      ),
    );
  }
}

class _PlayerArmsView extends StatelessWidget {
  const _PlayerArmsView();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PlayerArmsPainter(),
      size: Size.infinite,
    );
  }
}

class _PlayerArmsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final skinPaint = Paint()..color = const Color(0xFFFFCCBC);
    final outlinePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final sleevePaint = Paint()..color = const Color(0xFF1A237E);

    final w = size.width;
    final h = size.height;

    // Left arm
    final leftSleeve = Path()
      ..moveTo(0, h)
      ..lineTo(w * 0.05, h * 0.3)
      ..lineTo(w * 0.35, h * 0.1)
      ..lineTo(w * 0.38, h)
      ..close();
    canvas.drawPath(leftSleeve, sleevePaint);
    canvas.drawPath(leftSleeve, outlinePaint);

    // Left hand
    final leftHand = Path()
      ..moveTo(w * 0.2, h * 0.1)
      ..quadraticBezierTo(w * 0.1, -h * 0.1, w * 0.35, h * 0.08)
      ..quadraticBezierTo(w * 0.4, h * 0.2, w * 0.2, h * 0.1);
    canvas.drawPath(leftHand, skinPaint);
    canvas.drawPath(leftHand, outlinePaint);

    // Right arm
    final rightSleeve = Path()
      ..moveTo(w, h)
      ..lineTo(w * 0.95, h * 0.3)
      ..lineTo(w * 0.65, h * 0.1)
      ..lineTo(w * 0.62, h)
      ..close();
    canvas.drawPath(rightSleeve, sleevePaint);
    canvas.drawPath(rightSleeve, outlinePaint);

    // Right hand
    final rightHand = Path()
      ..moveTo(w * 0.8, h * 0.1)
      ..quadraticBezierTo(w * 0.9, -h * 0.1, w * 0.65, h * 0.08)
      ..quadraticBezierTo(w * 0.6, h * 0.2, w * 0.8, h * 0.1);
    canvas.drawPath(rightHand, skinPaint);
    canvas.drawPath(rightHand, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReshuffleBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        color: CartoonTheme.warningOrange,
        child: Text(
          '🔀 BARAJANDO ZAPATO NUEVO',
          textAlign: TextAlign.center,
          style: CartoonTheme.cartoonLabel(size: 14, color: Colors.white),
        ),
      ),
    );
  }
}

class _ResultOverlay extends StatelessWidget {
  final double result;
  const _ResultOverlay({required this.result});

  @override
  Widget build(BuildContext context) {
    if (result == 0) return const SizedBox.shrink();

    final isWin = result > 0;
    final color = isWin ? CartoonTheme.positiveGreen : CartoonTheme.negativeRed;
    final text = isWin
        ? '+\$${result.toStringAsFixed(0)}'
        : '-\$${result.abs().toStringAsFixed(0)}';

    return Positioned(
      top: 200,
      left: 0,
      right: 0,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          builder: (_, scale, child) => Transform.scale(
            scale: scale,
            child: child,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: CartoonTheme.cartoonShadow(color: Colors.black, offset: 4),
            ),
            child: Text(
              text,
              style: CartoonTheme.cartoonTitle(size: 36, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
