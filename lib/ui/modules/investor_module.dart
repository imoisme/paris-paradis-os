import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/count_up.dart';
import '../components/glass.dart';
import 'shared.dart';

class InvestorModule extends ConsumerWidget {
  const InvestorModule({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final night = t?.runNight ?? 9;
    final perNight = fin.baseRevenueMonthly / 26;
    final nightly = fin.launchCapital / fin.paybackTargetNight; // ~91.6k
    final recovered = (nightly * night).clamp(0, fin.launchCapital.toDouble()).toDouble();
    final progress = (recovered / fin.launchCapital).clamp(0.0, 1.0);

    return ModulePage(
      kicker: 'Investor Portal · Read-only',
      title: 'The room as an asset.',
      subtitle: 'Curated, live, and honest — your capital recovering night by night.',
      actions: [PPChip('CONFIDENTIAL', color: PP.gold, icon: Icons.lock_outline_rounded)],
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 920;
        return SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: wide ? 3 : 0, child: _gaugeCard(fin, night, recovered, progress)),
                SizedBox(width: wide ? 14 : 0, height: wide ? 0 : 14),
                Expanded(flex: wide ? 2 : 0, child: _digest(t, night)),
              ],
            ).animate().fadeIn(duration: 450.ms),
            const SizedBox(height: 14),
            Wrap(spacing: 12, runSpacing: 12, children: stagger([
              _tile('Launch capital', fin.launchCapital.toDouble(), fmtAEDk, PP.champagne, 'One-time'),
              _tile('Recovered to date', recovered, fmtAEDk, PP.teal, 'Night $night of run'),
              _tile('Base revenue / mo', fin.baseRevenueMonthly, fmtAEDk, PP.goldBright, 'Seeded model'),
              _tile('Monthly contribution', perNight * 26 - fin.departmentMonthly, fmtAEDk, PP.gold, 'After dept'),
              _tile('Payback target', fin.paybackTargetNight.toDouble(), (v) => 'Night ${v.toInt()}', PP.rose, 'Inside month one'),
            ], step: 50)),
            const SizedBox(height: 14),
            _reports(),
            const SizedBox(height: 6),
          ]),
        );
      }),
    );
  }

  Widget _gaugeCard(fin, int night, double recovered, double progress) => Block(
        label: 'Live Payback Meter',
        accent: PP.teal,
        trailing: PPChip('PROJECTED · NIGHT ${fin.paybackTargetNight}', color: PP.teal),
        child: Column(children: [
          const SizedBox(height: 4),
          PaybackGauge(progress: progress, targetNight: fin.paybackTargetNight, currentNight: night),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            CountUp(value: recovered, format: fmtAEDk, style: T.display(34, c: PP.teal, w: 800)),
            Text('  /  ${fmtAEDk(fin.launchCapital.toDouble())}', style: T.num(16, c: PP.muted)),
          ]),
          const SizedBox(height: 2),
          Text('of launch capital recovered', style: T.quote(15, c: PP.muted)),
          const SizedBox(height: 10),
        ]),
      );

  Widget _digest(t, int night) => Block(
        label: 'Since you last looked',
        accent: PP.gold,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final line in [
            ('${night - 1} nights banked, all above conservative floor', PP.teal, Icons.trending_up_rounded),
            ('Tonight\'s Cabaret at ${((t?.occupancy ?? .82) * 100).round()}% — weekend pace', PP.goldBright, Icons.event_seat_rounded),
            ('Payback tracking ahead of the Night-12 projection', PP.teal, Icons.flag_rounded),
            ('Film engine shipped 4 reels — reach +18% w/w', PP.rose, Icons.movie_creation_outlined),
            ('Zero contract or visa risk this fortnight', PP.gold, Icons.verified_user_outlined),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(line.$3, size: 15, color: line.$2),
                const SizedBox(width: 10),
                Expanded(child: Text(line.$1, style: T.body(13.5, c: PP.ink))),
              ]),
            ),
          const Spacer(),
          const Hairline(),
          const SizedBox(height: 8),
          Text('“Any city can buy a show. Almost no one can hand you the machine that keeps it full.”',
              style: T.quote(14.5, c: PP.goldBright)),
        ]),
      );

  Widget _reports() => Block(
        label: 'Auto report cards',
        trailing: Text('PDF EXPORT IN PART 3', style: T.label),
        child: Row(children: [
          for (final r in [('Daily', Icons.today_rounded), ('Weekly', Icons.date_range_rounded), ('Monthly', Icons.calendar_month_rounded)])
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: PP.hairline),
                  borderRadius: BorderRadius.circular(10),
                  gradient: PP.panelGradient,
                ),
                child: Row(children: [
                  Icon(r.$2, size: 18, color: PP.gold),
                  const SizedBox(width: 10),
                  Expanded(child: Text('${r.$1} digest', style: T.body(13, c: PP.ink))),
                  const Icon(Icons.download_rounded, size: 15, color: PP.muted),
                ]),
              ),
            ),
        ]),
      );

  Widget _tile(String l, double v, String Function(double) f, Color c, String sub) =>
      SizedBox(width: 196, child: GlassPanel(corners: true, child: StatTile(label: l, value: v, format: f, color: c, sub: sub)));
}

/// Custom-painted animated radial payback gauge — sweeping fill + glow.
class PaybackGauge extends StatelessWidget {
  final double progress; // 0..1
  final int targetNight;
  final int currentNight;
  const PaybackGauge({super.key, required this.progress, required this.targetNight, required this.currentNight});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => CustomPaint(
          painter: _GaugePainter(v),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 36),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(v * 100).round()}%', style: T.display(40, c: PP.teal, w: 800)),
                Text('RECOVERED', style: T.caps(9, c: PP.muted, w: 600, spacing: 0.24)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double v;
  _GaugePainter(this.v);
  static const _start = math.pi * 0.75; // 135°
  static const _sweep = math.pi * 1.5; // 270°

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.62);
    final r = math.min(size.width, size.height * 1.4) / 2 - 18;
    final rect = Rect.fromCircle(center: c, radius: r);

    // track
    canvas.drawArc(rect, _start, _sweep, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = PP.noir2.withValues(alpha: .9));
    // tick marks
    for (var i = 0; i <= 10; i++) {
      final a = _start + _sweep * (i / 10);
      final p1 = c + Offset(math.cos(a), math.sin(a)) * (r + 10);
      final p2 = c + Offset(math.cos(a), math.sin(a)) * (r + 15);
      canvas.drawLine(p1, p2, Paint()..color = PP.hairlineStrong..strokeWidth = 1);
    }

    // glow underlay
    canvas.drawArc(rect, _start, _sweep * v, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..color = PP.teal.withValues(alpha: .5));
    // fill
    canvas.drawArc(rect, _start, _sweep * v, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: _start, endAngle: _start + _sweep,
        colors: const [PP.teal, PP.goldBright, PP.teal],
      ).createShader(rect));

    // target marker
    final ta = _start + _sweep * 1.0;
    final tp = c + Offset(math.cos(ta), math.sin(ta)) * r;
    canvas.drawCircle(tp, 4, Paint()..color = PP.rose);

    // head dot
    final ha = _start + _sweep * v;
    final hp = c + Offset(math.cos(ha), math.sin(ha)) * r;
    canvas.drawCircle(hp, 6, Paint()..color = PP.champagne);
    canvas.drawCircle(hp, 6, Paint()
      ..style = PaintingStyle.stroke..strokeWidth = 2..color = PP.teal);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter o) => o.v != v;
}
