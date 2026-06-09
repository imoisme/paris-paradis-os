import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import 'shared.dart';

// shared night-series generator (deterministic)
List<double> _nightSeries(double perNight, {int n = 12}) {
  const pattern = [.72, .8, 1.28, .82, .9, 1.32, .76, .84, 1.3, .88, .94, 1.36];
  return [for (var i = 0; i < n; i++) perNight * pattern[i % pattern.length]];
}

FlTitlesData _titles({required String Function(double) bottom, double leftInterval = 70}) => FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, interval: leftInterval,
          getTitlesWidget: (v, _) => Text('${v.toInt()}k', style: T.bodyXs))),
      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
          getTitlesWidget: (v, _) => Text(bottom(v), style: T.bodyXs))),
    );

FlGridData _grid([double i = 70]) => FlGridData(show: true, drawVerticalLine: false, horizontalInterval: i,
    getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1));

// ════════════════════════ REVENUE ════════════════════════
class CeoRevenueScreen extends ConsumerWidget {
  const CeoRevenueScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final data = ref.watch(dataSourceProvider);
    final perNight = fin.baseRevenueMonthly / 26;
    final series = _nightSeries(perNight);
    final best = series.reduce((a, b) => a > b ? a : b);
    final worst = series.reduce((a, b) => a < b ? a : b);

    // revenue by zone (tonight)
    final zoneAgg = <String, ({int tables, int covers, double rev})>{};
    for (final t in data.tables) {
      final r = data.reservationForTable(t.id);
      final k = t.zone.label;
      final cur = zoneAgg[k] ?? (tables: 0, covers: 0, rev: 0.0);
      zoneAgg[k] = (tables: cur.tables + 1, covers: cur.covers + (r?.covers ?? 0), rev: cur.rev + (r?.spend ?? 0));
    }
    final totalRev = zoneAgg.values.fold<double>(0, (s, e) => s + e.rev);

    return ModulePage(
      kicker: 'CEO · Revenue',
      title: 'Where the money comes from.',
      subtitle: 'By night-type, edition and zone — tonight and across the run.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Revenue / night (base)', value: perNight, format: fmtAEDk, color: PP.goldBright, sub: 'seeded model'),
          KpiCard(label: 'Best night', value: best, format: fmtAEDk, color: PP.teal, sub: 'weekend Cabaret'),
          KpiCard(label: 'Softest night', value: worst, format: fmtAEDk, color: PP.gold, sub: 'mid-week'),
          KpiCard(label: 'On the floor now', value: totalRev, format: fmtAEDk, color: PP.rose, sub: 'tonight, live'),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Revenue trend · last 12 nights', accent: PP.teal, child: SizedBox(height: 200, child: LineChart(LineChartData(
          minY: 0, maxY: 280, gridData: _grid(), borderData: FlBorderData(show: false),
          titlesData: _titles(bottom: (v) => 'N${v.toInt() + 1}'),
          lineBarsData: [LineChartBarData(
            spots: [for (var i = 0; i < series.length; i++) FlSpot(i.toDouble(), series[i] / 1000)],
            isCurved: true, curveSmoothness: .3, color: PP.goldBright, barWidth: 2.4,
            dotData: FlDotData(show: true, getDotPainter: (s, _, __, ___) => FlDotCirclePainter(radius: 2.6, color: PP.goldBright, strokeWidth: 0)),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [PP.gold.withValues(alpha: .25), Colors.transparent])),
          )],
        )))),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'By night-type', child: PanelTable(
            headers: const ['Edition', 'Nights', 'Avg occ', 'Rev/night', 'Rev/month'],
            numericFrom: 1,
            rows: [
              ['Cabaret', '3 / wk', '78%', fmtAEDk(perNight * 1.15), fmtAEDk(perNight * 1.15 * 13)],
              ['Rouge', '3 / wk', '71%', fmtAEDk(perNight * 0.9), fmtAEDk(perNight * 0.9 * 13)],
              ['Monday', 'dark', '—', '—', '—'],
            ],
          )),
          Block(label: 'By zone · tonight', child: PanelTable(
            headers: const ['Zone', 'Tables', 'Covers', 'Revenue'],
            numericFrom: 1,
            rows: [for (final e in zoneAgg.entries) [e.key, '${e.value.tables}', '${e.value.covers}', fmtAEDk(e.value.rev)]],
          )),
        ], flexes: const [1, 1]),
      ]),
    );
  }
}

// ════════════════════════ COSTS ════════════════════════
class CeoCostsScreen extends ConsumerWidget {
  const CeoCostsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final items = [
      ('Company payroll', fin.companyPayroll, PP.goldBright),
      ('Crew payroll', fin.crewPayroll, PP.gold),
      ('Music & arrangement', fin.music, PP.teal),
      ('Film & content', fin.film, PP.rose),
    ];
    final dept = fin.departmentMonthly.toDouble();
    return ModulePage(
      kicker: 'CEO · Costs',
      title: 'Every dirham, accounted.',
      subtitle: 'The real salary model — launch ${fmtAEDk(fin.monthlyRunLaunch.toDouble())} / steady ${fmtAEDk(fin.monthlyRunSteady.toDouble())}.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Department / month', value: dept, format: fmtAEDk, color: PP.goldBright),
          KpiCard(label: 'Launch run', value: fin.monthlyRunLaunch.toDouble(), format: fmtAEDk, color: PP.rose),
          KpiCard(label: 'Steady run', value: fin.monthlyRunSteady.toDouble(), format: fmtAEDk, color: PP.teal),
          KpiCard(label: 'Cover ratio', value: fin.baseRevenueMonthly / dept, format: (v) => '${v.toStringAsFixed(1)}×', color: PP.gold, sub: 'rev ÷ dept'),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Cost lines', child: PanelTable(
            headers: const ['Line', 'Monthly', 'Share'],
            numericFrom: 1,
            rows: [for (final i in items) [i.$1, fmtAEDk(i.$2.toDouble()), fmtPct(i.$2 / dept)]],
            highlightRow: null,
          )),
          Block(label: 'Cost mix', accent: PP.rose, child: SizedBox(height: 200, child: Row(children: [
            Expanded(child: PieChart(PieChartData(sectionsSpace: 3, centerSpaceRadius: 40, sections: [
              for (final i in items) PieChartSectionData(value: i.$2.toDouble(), color: i.$3, radius: 24, showTitle: false),
            ]))),
            Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final i in items) Padding(padding: const EdgeInsets.only(bottom: 8), child: Legend(i.$3, '${i.$1} · ${fmtPct(i.$2 / dept)}')),
            ]),
            const SizedBox(width: 6),
          ]))),
        ], flexes: const [1, 1]),
        const SizedBox(height: 14),
        Block(label: 'Launch vs steady state', child: Column(children: [
          for (final r in [('Launch (pre-open ramp)', fin.monthlyRunLaunch, PP.rose), ('Steady state', fin.monthlyRunSteady, PP.teal)]) Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              SizedBox(width: 180, child: Text(r.$1, style: T.bodyS)),
              Expanded(child: MiniBar(value: r.$2 / 700000, color: r.$3, height: 10)),
              const SizedBox(width: 10),
              Text(fmtAEDk(r.$2.toDouble()), style: T.num(14, c: r.$3)),
            ]),
          ),
        ])),
      ]),
    );
  }
}

// ════════════════════════ SHOW QUALITY ════════════════════════
class CeoQualityScreen extends ConsumerWidget {
  const CeoQualityScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = [.92, .88, .95, .9, .86, .94, .97, .91, .93];
    return ModulePage(
      kicker: 'CEO · Show Quality',
      title: 'Excellence, measured nightly.',
      subtitle: 'Show-health, guest sentiment and the incident record.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Avg show health', value: 92, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
          KpiCard(label: 'Guest NPS', value: 74, format: (v) => v.toStringAsFixed(0), color: PP.goldBright, sub: 'world-class'),
          KpiCard(label: 'Incidents · 9 nights', value: 3, format: (v) => v.toInt().toString(), color: PP.gold, sub: 'all recovered'),
          KpiCard(label: 'On-time curtain', value: 100, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Show-health trend', accent: PP.teal, child: SizedBox(height: 190, child: LineChart(LineChartData(
          minY: 70, maxY: 100, gridData: _grid(10), borderData: FlBorderData(show: false),
          titlesData: _titles(bottom: (v) => 'N${v.toInt() + 1}', leftInterval: 10),
          lineBarsData: [LineChartBarData(
            spots: [for (var i = 0; i < health.length; i++) FlSpot(i.toDouble(), health[i] * 100)],
            isCurved: true, color: PP.teal, barWidth: 2.4,
            dotData: FlDotData(show: true, getDotPainter: (s, _, __, ___) => FlDotCirclePainter(radius: 2.4, color: PP.teal, strokeWidth: 0)),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [PP.teal.withValues(alpha: .22), Colors.transparent])),
          )],
        )))),
        const SizedBox(height: 14),
        Block(label: 'Incident history', child: PanelTable(
          headers: const ['Night', 'Block', 'Incident', 'Resolution'],
          numericFrom: 99,
          flex: const [1, 1, 4, 3],
          rows: const [
            ['N7', 'II', 'Quick-change tight — Andrei', 'Recovered, no hold'],
            ['N5', 'I', 'Table 14 below min-spend', 'Upsell, cleared'],
            ['N3', 'III', 'Fly cue late', 'HOLD 20s, resumed'],
          ],
        )),
      ]),
    );
  }
}

// ════════════════════════ FORECAST ════════════════════════
class CeoForecastScreen extends ConsumerWidget {
  const CeoForecastScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final perNight = fin.baseRevenueMonthly / 26;
    final actual = _nightSeries(perNight, n: 9);
    return ModulePage(
      kicker: 'CEO · Forecast',
      title: 'Projection vs actual.',
      subtitle: 'Tracking ahead of plan — the case for the next edition drop.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Projected month', value: fin.baseRevenueMonthly, format: fmtAEDk, color: PP.goldBright),
          KpiCard(label: 'Tracking', value: 104, format: (v) => '+${(v - 100).toStringAsFixed(0)}%', color: PP.teal, sub: 'vs plan'),
          KpiCard(label: 'Payback night', value: fin.paybackTargetNight.toDouble(), format: (v) => 'N${v.toInt()}', color: PP.rose),
          KpiCard(label: 'Annual run-rate', value: fin.baseRevenueMonthly * 12, format: (v) => 'AED ${(v / 1000000).toStringAsFixed(1)}M', color: PP.gold),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Projection vs actual · 18 nights', accent: PP.teal, trailing: Row(children: const [
          Legend(PP.goldBright, 'Actual'), SizedBox(width: 10), Legend(PP.teal, 'Projected'),
        ]), child: SizedBox(height: 210, child: LineChart(LineChartData(
          minY: 0, maxY: 280, gridData: _grid(), borderData: FlBorderData(show: false),
          titlesData: _titles(bottom: (v) => 'N${v.toInt() + 1}'),
          lineBarsData: [
            LineChartBarData(
              spots: [for (var i = 0; i < 18; i++) FlSpot(i.toDouble(), perNight * (1 + i * 0.01) / 1000)],
              isCurved: true, color: PP.teal.withValues(alpha: .8), barWidth: 2, dashArray: [5, 4], dotData: const FlDotData(show: false),
            ),
            LineChartBarData(
              spots: [for (var i = 0; i < actual.length; i++) FlSpot(i.toDouble(), actual[i] / 1000)],
              isCurved: true, color: PP.goldBright, barWidth: 2.6,
              dotData: FlDotData(show: true, getDotPainter: (s, _, __, ___) => FlDotCirclePainter(radius: 2.4, color: PP.goldBright, strokeWidth: 0)),
            ),
          ],
        )))),
        const SizedBox(height: 14),
        Block(label: 'Assumptions', accent: PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final a in const [
            ('Occupancy', '72% base · 85% upside', PhosphorIconsRegular.armchair),
            ('Min-spend', 'AED 800 standard · 1,000 premium', PhosphorIconsRegular.coins),
            ('Edition drops', 'Quarterly — free PR calendar', PhosphorIconsRegular.confetti),
            ('Ancillary', 'Buyouts + sponsor not yet counted', PhosphorIconsRegular.gift),
          ]) Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
            Icon(a.$3, size: 16, color: PP.gold), const SizedBox(width: 10),
            SizedBox(width: 140, child: Text(a.$1, style: T.bodyS)),
            Expanded(child: Text(a.$2, style: T.body(13, c: PP.ink))),
          ])),
        ])),
      ]),
    );
  }
}
