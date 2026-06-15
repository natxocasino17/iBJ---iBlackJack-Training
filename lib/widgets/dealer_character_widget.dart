import 'package:flutter/material.dart';
import '../theme/cartoon_theme.dart';

class DealerCharacterWidget extends StatefulWidget {
  final String comment;
  final bool isAnimating;

  const DealerCharacterWidget({
    super.key,
    required this.comment,
    this.isAnimating = false,
  });

  @override
  State<DealerCharacterWidget> createState() => _DealerCharacterWidgetState();
}

class _DealerCharacterWidgetState extends State<DealerCharacterWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounce = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(DealerCharacterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _controller.repeat(reverse: true);
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _controller.stop();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Speech bubble
        if (widget.comment.isNotEmpty) _buildSpeechBubble(),
        const SizedBox(height: 4),
        // Dealer character
        AnimatedBuilder(
          animation: _bounce,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, _bounce.value),
            child: child,
          ),
          child: CustomPaint(
            size: const Size(80, 100),
            painter: _DealerPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeechBubble() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: CartoonTheme.speechBubble,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 2.5),
        boxShadow: CartoonTheme.cartoonShadow(offset: 3),
      ),
      child: Text(
        widget.comment,
        style: CartoonTheme.cartoonBody(size: 13, color: Colors.black87),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _DealerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Hat
    final hatPaint = Paint()..color = CartoonTheme.dealerHat;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.15, h * 0.02, w * 0.7, h * 0.22), const Radius.circular(4)),
      hatPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.15, h * 0.02, w * 0.7, h * 0.22), const Radius.circular(4)),
      outline,
    );
    // Hat brim
    final brimPaint = Paint()..color = CartoonTheme.dealerHat;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.05, h * 0.22, w * 0.9, h * 0.05), const Radius.circular(2)),
      brimPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.05, h * 0.22, w * 0.9, h * 0.05), const Radius.circular(2)),
      outline,
    );
    // Hat band
    final bandPaint = Paint()..color = CartoonTheme.tableGold;
    canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.19, w * 0.7, h * 0.04), bandPaint);

    // Head
    final skinPaint = Paint()..color = CartoonTheme.dealerSkin;
    canvas.drawOval(
      Rect.fromLTWH(w * 0.18, h * 0.26, w * 0.64, h * 0.28),
      skinPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.18, h * 0.26, w * 0.64, h * 0.28),
      outline,
    );

    // Eyes (big cartoon eyes)
    final whitePaint = Paint()..color = Colors.white;
    final eyePaint = Paint()..color = Colors.black;
    // Left eye
    canvas.drawOval(Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.18, h * 0.12), whitePaint);
    canvas.drawOval(Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.18, h * 0.12), outline);
    canvas.drawCircle(Offset(w * 0.36, h * 0.37), w * 0.05, eyePaint);
    canvas.drawCircle(Offset(w * 0.38, h * 0.35), w * 0.02, whitePaint);
    // Right eye
    canvas.drawOval(Rect.fromLTWH(w * 0.55, h * 0.31, w * 0.18, h * 0.12), whitePaint);
    canvas.drawOval(Rect.fromLTWH(w * 0.55, h * 0.31, w * 0.18, h * 0.12), outline);
    canvas.drawCircle(Offset(w * 0.64, h * 0.37), w * 0.05, eyePaint);
    canvas.drawCircle(Offset(w * 0.66, h * 0.35), w * 0.02, whitePaint);

    // Eyebrows (arched - sarcastic expression)
    final browPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final path1 = Path()
      ..moveTo(w * 0.27, h * 0.295)
      ..quadraticBezierTo(w * 0.36, h * 0.265, w * 0.45, h * 0.295);
    canvas.drawPath(path1, browPaint);
    final path2 = Path()
      ..moveTo(w * 0.55, h * 0.295)
      ..quadraticBezierTo(w * 0.64, h * 0.265, w * 0.73, h * 0.295);
    canvas.drawPath(path2, browPaint);

    // Smirk (sarcastic smile)
    final smirkPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final smirkPath = Path()
      ..moveTo(w * 0.35, h * 0.47)
      ..quadraticBezierTo(w * 0.5, h * 0.53, w * 0.68, h * 0.46);
    canvas.drawPath(smirkPath, smirkPaint);

    // Suit collar & bow tie
    final suitPaint = Paint()..color = CartoonTheme.dealerShirt;
    // Left collar
    final collarPath = Path()
      ..moveTo(w * 0.3, h * 0.54)
      ..lineTo(w * 0.5, h * 0.62)
      ..lineTo(w * 0.25, h * 0.75)
      ..close();
    canvas.drawPath(collarPath, suitPaint);
    canvas.drawPath(collarPath, outline);
    // Right collar
    final collarPath2 = Path()
      ..moveTo(w * 0.7, h * 0.54)
      ..lineTo(w * 0.5, h * 0.62)
      ..lineTo(w * 0.75, h * 0.75)
      ..close();
    canvas.drawPath(collarPath2, suitPaint);
    canvas.drawPath(collarPath2, outline);

    // Bow tie
    final bowPaint = Paint()..color = CartoonTheme.dealerBowTie;
    final bowLeft = Path()
      ..moveTo(w * 0.5, h * 0.60)
      ..lineTo(w * 0.35, h * 0.565)
      ..lineTo(w * 0.38, h * 0.615)
      ..close();
    final bowRight = Path()
      ..moveTo(w * 0.5, h * 0.60)
      ..lineTo(w * 0.65, h * 0.565)
      ..lineTo(w * 0.62, h * 0.615)
      ..close();
    canvas.drawPath(bowLeft, bowPaint);
    canvas.drawPath(bowLeft, outline);
    canvas.drawPath(bowRight, bowPaint);
    canvas.drawPath(bowRight, outline);
    canvas.drawCircle(Offset(w * 0.5, h * 0.60), w * 0.04, bowPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.60), w * 0.04, outline);

    // Body
    final bodyPath = Path()
      ..moveTo(w * 0.15, h * 0.75)
      ..lineTo(w * 0.85, h * 0.75)
      ..lineTo(w * 0.95, h)
      ..lineTo(w * 0.05, h)
      ..close();
    canvas.drawPath(bodyPath, suitPaint);
    canvas.drawPath(bodyPath, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
