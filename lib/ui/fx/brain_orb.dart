import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// The "Brain" — an animated pulsing orb. Custom-painted (no .riv asset needed),
/// architected so a Rive artboard can drop in later.
class BrainOrb extends StatefulWidget {
  final double size;
  final Color color;
  final bool active;
  const BrainOrb({super.key, this.size = 120, this.color = PP.teal, this.active = true});
  @override
  State<BrainOrb> createState() => _BrainOrbState();
}

class _BrainOrbState extends State<BrainOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _OrbPainter(_c.value, widget.color, widget.active),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double t;
  final Color color;
  final bool active;
  _OrbPainter(this.t, this.color, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);

    // glow
    canvas.drawCircle(
      c, r * (0.8 + pulse * 0.12),
      Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: active ? .35 : .15),
          color.withValues(alpha: .04),
          Colors.transparent,
        ], stops: const [0, .6, 1]).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // orbiting rings
    for (var i = 0; i < 3; i++) {
      final a = t * math.pi * 2 * (i.isEven ? 1 : -1) + i * 1.2;
      final rr = r * (0.42 + i * 0.16);
      final rect = Rect.fromCenter(center: c, width: rr * 2, height: rr * 1.1);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.translate(-c.dx, -c.dy);
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = (i == 0 ? PP.goldBright : color).withValues(alpha: .35 + pulse * .2),
      );
      canvas.restore();
    }

    // core
    canvas.drawCircle(
      c, r * (0.20 + pulse * 0.03),
      Paint()
        ..shader = RadialGradient(colors: [PP.champagne, color])
            .createShader(Rect.fromCircle(center: c, radius: r * 0.24)),
    );

    // particles
    final pr = Paint()..color = PP.goldBright.withValues(alpha: .7);
    for (var i = 0; i < 9; i++) {
      final a = t * math.pi * 2 + i * (math.pi * 2 / 9);
      final rr = r * (0.55 + 0.25 * math.sin(t * 6 + i));
      canvas.drawCircle(c + Offset(math.cos(a) * rr, math.sin(a) * rr * 0.6), 1.6, pr);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter o) => o.t != t;
}
