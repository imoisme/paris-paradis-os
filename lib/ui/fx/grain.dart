import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle film-grain overlay (opacity ~.04). Points precomputed once.
class GrainOverlay extends StatelessWidget {
  final double opacity;
  const GrainOverlay({super.key, this.opacity = .04});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(painter: _GrainPainter(opacity), size: Size.infinite),
      );
}

class _GrainPainter extends CustomPainter {
  final double opacity;
  _GrainPainter(this.opacity);
  static final List<Offset> _pts = _gen();
  static List<Offset> _gen() {
    final r = math.Random(7);
    return List.generate(2600, (_) => Offset(r.nextDouble(), r.nextDouble()));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFFF3E9D4).withValues(alpha: opacity);
    for (final o in _pts) {
      canvas.drawRect(
        Rect.fromLTWH(o.dx * size.width, o.dy * size.height, 1.1, 1.1),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter o) => false;
}
