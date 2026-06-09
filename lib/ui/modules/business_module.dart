import 'package:fl_chart/fl_chart.dart';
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

class BusinessModule extends ConsumerWidget {
  const BusinessModule({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final perNight = fin.baseRevenueMonthly / 26;
    final live = t?.liveRevenue ?? perNight * .55;
    final mtd = t?.mtdRevenue ?? perNight * 8.5;
    final occ = t?.occupancy ?? 0.78;
    final guests = (occ * 270).round();
    final spendGuest = live / guests;
    final revpash = perNight / (270 * 2.5);
    final targetMtd = perNight * 9;

    final nights = _nights(perNight);

    return ModulePage(
      kicker: 'Business · CEO Cockpit',
      title: 'The truth, nightly.',
      subtitle: 'Live revenue, cost and contribution — refreshed every beat of the show.',
      actions: [
        if (t?.isShowtime ?? false)
          PPChip('LIVE TICKING', color: PP.teal, icon: Icons.bolt_rounded, filled: true)
              .animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: .6, end: 1, duration: 900.ms),
      ],
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 980;
        return SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // KPI strip
            Wrap(spacing: 12, runSpacing: 12, children: stagger([
              _kpi('Live revenue · tonight', live, fmtAED, PP.teal, sub: 'Target ${fmtAEDk(perNight)}'),
              _kpi('MTD revenue', mtd, fmtAEDk, PP.goldBright, sub: 'vs ${fmtAEDk(targetMtd)} target'),
              _Occ(occ),
              _kpi('Spend / guest', spendGuest, fmtAED, PP.champagne, sub: '$guests covers in'),
              _kpi('RevPASH', revpash, (v) => fmtAED(v), PP.rose, sub: 'per seat · hour'),
            ], step: 50)),
            const SizedBox(height: 14),
            Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: wide ? 2 : 0, child: _trend(nights, perNight)),
                SizedBox(width: wide ? 14 : 0, height: wide ? 0 : 14),
                Expanded(flex: wide ? 1 : 0, child: _showSplit()),
              ],
            ).animate().fadeIn(delay: 220.ms, duration: 450.ms),
            const SizedBox(height: 14),
            Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _weekendBars(perNight)),
                SizedBox(width: wide ? 14 : 0, height: wide ? 0 : 14),
                Expanded(child: _costPanel(fin, perNight)),
              ],
            ).animate().fadeIn(delay: 320.ms, duration: 450.ms),
            const SizedBox(height: 6),
          ]),
        );
      }),
    );
  }

  Widget _kpi(String l, double v, String Function(double) f, Color c, {String? sub}) =>
      SizedBox(width: 200, child: GlassPanel(corners: true, child: StatTile(label: l, value: v, format: f, color: c, sub: sub)));

  // ── Charts ──────────────────────────────────────────────────────
  Widget _trend(List<_N> nights, double target) => Block(
        label: 'Revenue trend · last 12 nights',
        accent: PP.teal,
        trailing: Row(children: [_legend(PP.goldBright, 'Actual'), const SizedBox(width: 10), _legend(PP.teal.withValues(alpha: .6), 'Target')]),
        child: SizedBox(
          height: 188,
          child: LineChart(LineChartData(
            minY: 0,
            maxY: 280,
            gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 70,
                getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1)),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 70,
                  getTitlesWidget: (v, _) => Text('${v.toInt()}k', style: T.bodyXs))),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 2,
                  getTitlesWidget: (v, _) => Text('N${v.toInt() + 1}', style: T.bodyXs))),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: [for (var i = 0; i < nights.length; i++) FlSpot(i.toDouble(), target / 1000)],
                isCurved: false, color: PP.teal.withValues(alpha: .45), barWidth: 1.2, dotData: const FlDotData(show: false),
                dashArray: [4, 4],
              ),
              LineChartBarData(
                spots: [for (var i = 0; i < nights.length; i++) FlSpot(i.toDouble(), nights[i].rev / 1000)],
                isCurved: true, curveSmoothness: .3, color: PP.goldBright, barWidth: 2.4,
                dotData: FlDotData(show: true, getDotPainter: (s, _, __, ___) =>
                    FlDotCirclePainter(radius: 2.6, color: PP.goldBright, strokeWidth: 0)),
                belowBarData: BarAreaData(show: true, gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [PP.gold.withValues(alpha: .25), Colors.transparent])),
              ),
            ],
          )),
        ),
      );

  Widget _showSplit() => Block(
        label: 'Cabaret vs Rouge · share',
        accent: PP.rose,
        child: SizedBox(
          height: 188,
          child: Row(children: [
            Expanded(
              child: PieChart(PieChartData(
                sectionsSpace: 3, centerSpaceRadius: 38,
                sections: [
                  PieChartSectionData(value: 58, color: PP.goldBright, radius: 26, showTitle: false),
                  PieChartSectionData(value: 42, color: PP.rose, radius: 22, showTitle: false),
                ],
              )),
            ),
            Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              _legend(PP.goldBright, 'Cabaret · 58%'),
              const SizedBox(height: 8),
              _legend(PP.rose, 'Rouge · 42%'),
              const SizedBox(height: 14),
              Text('Tue/Thu/Sat', style: T.bodyXs),
              Text('Wed/Fri/Sun', style: T.bodyXs),
            ]),
            const SizedBox(width: 6),
          ]),
        ),
      );

  Widget _weekendBars(double perNight) {
    final wknd = perNight * 1.28 / 1000, wkdy = perNight * 0.82 / 1000;
    return Block(
      label: 'Weekend vs weekday · per night',
      child: SizedBox(
        height: 170,
        child: BarChart(BarChartData(
          maxY: 280,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 70,
              getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1)),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 70,
                getTitlesWidget: (v, _) => Text('${v.toInt()}k', style: T.bodyXs))),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
                getTitlesWidget: (v, _) => Text(['Conserv.', 'Weekday', 'Base', 'Weekend', 'Upside'][v.toInt().clamp(0, 4)], style: T.bodyXs))),
          ),
          barGroups: [
            _bar(0, perNight * .72 / 1000, PP.muted),
            _bar(1, wkdy, PP.gold),
            _bar(2, perNight / 1000, PP.goldBright),
            _bar(3, wknd, PP.teal),
            _bar(4, perNight * 1.45 / 1000, PP.rose),
          ],
        )),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color c) => BarChartGroupData(x: x, barRods: [
        BarChartRodData(toY: y, width: 22, color: c, borderRadius: BorderRadius.circular(3),
            backDrawRodData: BackgroundBarChartRodData(show: true, toY: 280, color: PP.noir2.withValues(alpha: .5))),
      ]);

  Widget _costPanel(fin, double perNight) {
    final items = [
      ('Company payroll', fin.companyPayroll, PP.goldBright),
      ('Crew payroll', fin.crewPayroll, PP.gold),
      ('Music & arrangement', fin.music, PP.teal),
      ('Film & content', fin.film, PP.rose),
    ];
    final dept = fin.departmentMonthly.toDouble();
    final monthlyRev = perNight * 26;
    final contribution = monthlyRev - dept;
    return Block(
      label: 'Monthly cost vs contribution',
      trailing: Text('DEPT ${fmtAEDk(dept)}', style: T.caps(9, c: PP.muted, w: 600, spacing: 0.12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final it in items) ...[
          Row(children: [
            Expanded(child: Text(it.$1, style: T.bodyS)),
            Text(fmtAEDk(it.$2.toDouble()), style: T.num(13, c: it.$3)),
          ]),
          const SizedBox(height: 5),
          MiniBar(value: it.$2 / dept, color: it.$3),
          const SizedBox(height: 10),
        ],
        const Hairline(),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text('Monthly revenue (base)', style: T.bodyS)),
          Text(fmtAEDk(monthlyRev), style: T.num(14, c: PP.champagne)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text('Contribution after dept', style: T.body(13.5, c: PP.goldBright))),
          CountUp(value: contribution, format: fmtAEDk, style: T.num(18, c: PP.teal)),
        ]),
        const SizedBox(height: 6),
        Text('Dept covered at under 10% occupancy · ${(monthlyRev / dept).toStringAsFixed(1)}× cover',
            style: T.quote(13, c: PP.muted)),
      ]),
    );
  }

  Widget _legend(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(t, style: T.bodyXs),
      ]);

  List<_N> _nights(double target) {
    final out = <_N>[];
    const pattern = [.72, .8, 1.28, .82, .9, 1.32, .76, .84, 1.3, .88, .94, 1.36];
    for (var i = 0; i < 12; i++) {
      out.add(_N(target * pattern[i]));
    }
    return out;
  }
}

class _N {
  final double rev;
  _N(this.rev);
}

class _Occ extends StatelessWidget {
  final double occ;
  const _Occ(this.occ);
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 200,
        child: GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('OCCUPANCY · TONIGHT', style: T.label),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            CountUp(value: occ * 100, format: (v) => v.toStringAsFixed(0), style: T.stat.copyWith(color: PP.goldBright)),
            Text('%', style: T.num(20, c: PP.gold)),
            const Spacer(),
            Text('${(occ * 270).round()}/270', style: T.bodyXs),
          ]),
          const SizedBox(height: 8),
          MiniBar(value: occ, color: PP.goldBright),
        ])),
      );
}
