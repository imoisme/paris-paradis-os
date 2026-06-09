import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';

/// Standard animated module page: kicker + Playfair title + subtitle + body.
class ModulePage extends StatelessWidget {
  final String kicker;
  final String title;
  final String subtitle;
  final Widget child;
  final List<Widget> actions;
  const ModulePage({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.child,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(kicker.toUpperCase(), style: T.eyebrow),
              const SizedBox(height: 6),
              Text(title, style: T.h2),
              const SizedBox(height: 3),
              Text(subtitle, style: T.bodyS),
            ]).animate().fadeIn(duration: 350.ms).slideY(begin: -0.15, end: 0),
          ),
          ...actions,
        ]),
        const SizedBox(height: 16),
        Expanded(child: child),
      ]),
    );
  }
}

/// Staggered reveal helper for a list of cards.
List<Widget> stagger(List<Widget> children, {int step = 60}) => [
      for (var i = 0; i < children.length; i++)
        children[i].animate().fadeIn(delay: (i * step).ms, duration: 380.ms).slideY(begin: 0.12, end: 0),
    ];

/// Animated circular progress ring (readiness, health, etc.).
class ProgressRing extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final Color color;
  final String? center;
  final double stroke;
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 56,
    this.color = PP.teal,
    this.center,
    this.stroke = 5,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => CustomPaint(
          painter: _RingPainter(v, color, stroke),
          child: Center(
            child: Text(center ?? '${(v * 100).round()}',
                style: T.num(size * 0.28, c: color)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  final double stroke;
  _RingPainter(this.v, this.color, this.stroke);
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = (s.width - stroke) / 2;
    canvas.drawCircle(c, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = PP.hairline);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      v * math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [color.withValues(alpha: .5), color],
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.color != color;
}

/// Simple animated horizontal bar.
class MiniBar extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final double height;
  const MiniBar({super.key, required this.value, this.color = PP.gold, this.height = 6});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(children: [
          Container(height: height, color: PP.noir2.withValues(alpha: .8)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => FractionallySizedBox(
              widthFactor: v,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withValues(alpha: .6), color]),
                ),
              ),
            ),
          ),
        ]),
      );
}

/// Section heading inside a module body.
class Block extends StatelessWidget {
  final String label;
  final Widget child;
  final Widget? trailing;
  final Color? accent;
  const Block({super.key, required this.label, required this.child, this.trailing, this.accent});
  @override
  Widget build(BuildContext context) => GlassPanel(
        corners: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionLabel(label, trailing: trailing, color: accent),
          const SizedBox(height: 12),
          child,
        ]),
      );
}
