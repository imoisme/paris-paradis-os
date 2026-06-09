import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/count_up.dart';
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

/// Fixed-width KPI card with an animated value — the dashboard staple.
class KpiCard extends StatelessWidget {
  final String label;
  final double value;
  final String Function(double) format;
  final Color color;
  final String? sub;
  final IconData? icon;
  final double width;
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.format,
    this.color = PP.goldBright,
    this.sub,
    this.icon,
    this.width = 196,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: GlassPanel(
          corners: true,
          child: StatTile(label: label, value: value, format: format, color: color, sub: sub, icon: icon),
        ),
      );
}

/// Plain stat card with a string value (non-animated, for labels like "Act II").
class InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? sub;
  final IconData? icon;
  final double width;
  const InfoCard({super.key, required this.label, required this.value, this.color = PP.goldBright, this.sub, this.icon, this.width = 196});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            if (icon != null) ...[Icon(icon, size: 13, color: PP.muted), const SizedBox(width: 6)],
            Expanded(child: Text(label.toUpperCase(), style: T.label)),
          ]),
          const SizedBox(height: 8),
          Text(value, style: T.stat.copyWith(color: color, fontSize: 30)),
          if (sub != null) ...[const SizedBox(height: 4), Text(sub!, style: T.bodyXs)],
        ])),
      );
}

/// Lightweight data table — headers + string rows, numeric columns right-aligned.
class PanelTable extends StatelessWidget {
  final List<String> headers;
  final List<List<String>> rows;
  final int numericFrom; // columns >= this index are right-aligned & gold
  final int? highlightRow;
  final List<int>? flex;
  const PanelTable({
    super.key,
    required this.headers,
    required this.rows,
    this.numericFrom = 1,
    this.highlightRow,
    this.flex,
  });

  int _flex(int i) => (flex != null && i < flex!.length) ? flex![i] : (i == 0 ? 3 : 2);

  @override
  Widget build(BuildContext context) {
    Widget cell(String t, int i, {bool head = false, bool hl = false}) {
      final right = i >= numericFrom;
      return Expanded(
        flex: _flex(i),
        child: Text(
          t,
          textAlign: right ? TextAlign.right : TextAlign.left,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: head
              ? T.caps(10, c: PP.gold, w: 600, spacing: 0.12)
              : right
                  ? T.num(13, c: hl ? PP.goldBright : PP.gold)
                  : T.body(13, c: hl ? PP.champagne : PP.ink),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [for (var i = 0; i < headers.length; i++) cell(headers[i], i, head: true)]),
      ),
      Container(height: 1, color: PP.hairlineStrong),
      for (var r = 0; r < rows.length; r++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: r == highlightRow ? PP.oxblood.withValues(alpha: .28) : null,
            border: Border(bottom: BorderSide(color: PP.hairline)),
          ),
          child: Row(children: [for (var i = 0; i < rows[r].length; i++) cell(rows[r][i], i, hl: r == highlightRow)]),
        ),
    ]);
  }
}

/// Two-column responsive row that stacks on narrow widths.
class Cols extends StatelessWidget {
  final List<Widget> children;
  final List<int> flexes;
  final double gap;
  final double breakAt;
  const Cols(this.children, {super.key, this.flexes = const [1, 1], this.gap = 12, this.breakAt = 900});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > breakAt;
        if (!wide) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < children.length; i++) ...[children[i], if (i < children.length - 1) SizedBox(height: gap)],
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < children.length; i++) ...[
            Expanded(flex: i < flexes.length ? flexes[i] : 1, child: children[i]),
            if (i < children.length - 1) SizedBox(width: gap),
          ],
        ]);
      });
}

/// Legend dot + label.
class Legend extends StatelessWidget {
  final Color color;
  final String text;
  const Legend(this.color, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(text, style: T.bodyXs),
      ]);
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
