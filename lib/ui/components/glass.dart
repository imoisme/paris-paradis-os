import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Frosted glass panel over the dark mesh — hairline gold top border,
/// soft inner gradient, optional deco corner brackets.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool corners;
  final bool glow;
  final Color? accent;
  final double radius;
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.corners = false,
    this.glow = false,
    this.accent,
    this.radius = PP.r,
  });

  @override
  Widget build(BuildContext context) {
    final a = accent ?? PP.gold;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            gradient: PP.panelGradient,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: PP.hairline),
            boxShadow: glow
                ? [BoxShadow(color: a.withValues(alpha: .12), blurRadius: 26, spreadRadius: -4)]
                : null,
          ),
          child: Stack(
            children: [
              // hairline gold top accent
              Positioned(
                top: 0, left: 0, right: 0,
                child: Container(
                  height: 1.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.transparent, a.withValues(alpha: .6), Colors.transparent,
                    ]),
                  ),
                ),
              ),
              if (corners) Positioned.fill(child: CustomPaint(painter: _CornerPainter(a))),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color c;
  _CornerPainter(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = c.withValues(alpha: .5)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    const len = 12.0, m = 7.0;
    void corner(Offset o, int dx, int dy) {
      canvas.drawLine(o, o.translate(len * dx, 0), p);
      canvas.drawLine(o, o.translate(0, len * dy), p);
    }
    corner(const Offset(m, m), 1, 1);
    corner(Offset(s.width - m, m), -1, 1);
    corner(Offset(m, s.height - m), 1, -1);
    corner(Offset(s.width - m, s.height - m), -1, -1);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter o) => o.c != c;
}

/// Cinzel eyebrow + optional trailing widget.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final Color? color;
  const SectionLabel(this.text, {super.key, this.trailing, this.color});
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(width: 6, height: 6, margin: const EdgeInsets.only(right: 9),
              decoration: BoxDecoration(color: color ?? PP.gold, borderRadius: BorderRadius.circular(1))),
          Text(text.toUpperCase(), style: T.eyebrow.copyWith(color: color ?? PP.goldBright)),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      );
}

/// Thin gold gradient divider.
class Hairline extends StatelessWidget {
  final double opacity;
  const Hairline({super.key, this.opacity = .5});
  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            Colors.transparent, PP.gold.withValues(alpha: opacity), Colors.transparent,
          ]),
        ),
      );
}

/// Small pill chip.
class PPChip extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool filled;
  const PPChip(this.text, {super.key, this.color = PP.gold, this.icon, this.filled = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: filled ? color.withValues(alpha: .16) : Colors.transparent,
          border: Border.all(color: color.withValues(alpha: .5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 11, color: color), const SizedBox(width: 5)],
          Text(text, style: T.caps(9.5, c: color, w: 600, spacing: 0.14)),
        ]),
      );
}
