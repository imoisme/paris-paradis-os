import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:paris_paradis_os/theme/icons_shim.dart';
import 'package:printing/printing.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

class InvestorPerformanceScreen extends ConsumerWidget {
  const InvestorPerformanceScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fin = ref.watch(financeProvider);
    final perNight = fin.baseRevenueMonthly / 26;
    const rev = <double>[.72, .8, 1.28, .82, .9, 1.32, .76, .84, 1.3];
    const occ = <double>[60, 64, 85, 66, 70, 86, 62, 68, 84];
    const reach = <double>[120, 180, 240, 300, 360, 520, 610, 740, 860];
    return ModulePage(
      kicker: 'Investor · Performance',
      title: 'The trend lines that matter.',
      subtitle: 'Revenue, occupancy and the content engine — all climbing.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Revenue MTD', value: perNight * 9, format: fmtAEDk, color: PP.goldBright),
          KpiCard(label: 'Avg occupancy', value: 78, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
          KpiCard(label: 'Content reach', value: 1840000, format: (v) => '${(v / 1000000).toStringAsFixed(1)}M', color: PP.rose, sub: '+18% w/w'),
          KpiCard(label: 'ROI multiple', value: 4.2, format: (v) => '${v.toStringAsFixed(1)}×', color: PP.gold, sub: 'annualised'),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Revenue trend · per night (k AED)', accent: PP.goldBright, child: SizedBox(height: 180, child: LineChart(LineChartData(
          minY: 0, maxY: 280, gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 70, getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1)),
          borderData: FlBorderData(show: false), titlesData: const FlTitlesData(show: false),
          lineBarsData: [LineChartBarData(
            spots: [for (var i = 0; i < rev.length; i++) FlSpot(i.toDouble(), perNight * rev[i] / 1000)],
            isCurved: true, color: PP.goldBright, barWidth: 2.6, dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [PP.gold.withValues(alpha: .25), Colors.transparent])),
          )],
        )))),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Occupancy trend', accent: PP.teal, child: SizedBox(height: 160, child: LineChart(LineChartData(
            minY: 40, maxY: 100, gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 20, getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1)),
            borderData: FlBorderData(show: false), titlesData: const FlTitlesData(show: false),
            lineBarsData: [LineChartBarData(spots: [for (var i = 0; i < occ.length; i++) FlSpot(i.toDouble(), occ[i])], isCurved: true, color: PP.teal, barWidth: 2.4, dotData: const FlDotData(show: false))],
          )))),
          Block(label: 'Content reach (k)', accent: PP.rose, child: SizedBox(height: 160, child: BarChart(BarChartData(
            maxY: 1000, gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 250, getDrawingHorizontalLine: (_) => FlLine(color: PP.hairline, strokeWidth: 1)),
            borderData: FlBorderData(show: false), titlesData: const FlTitlesData(show: false),
            barGroups: [for (var i = 0; i < reach.length; i++) BarChartGroupData(x: i, barRods: [BarChartRodData(toY: reach[i], width: 11, color: PP.rose, borderRadius: BorderRadius.circular(2))])],
          )))),
        ], flexes: const [1, 1]),
      ]),
    );
  }
}

class InvestorReportsScreen extends ConsumerWidget {
  const InvestorReportsScreen({super.key});

  Future<void> _exportPdf(WidgetRef ref, String period) async {
    final fin = ref.read(financeProvider);
    final data = ref.read(dataSourceProvider);
    final perNight = fin.baseRevenueMonthly / 26;
    final doc = pw.Document();
    pw.Widget row(String k, String v) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(k, style: const pw.TextStyle(fontSize: 11, color: PdfColor.fromInt(0xFF6b5a3e))),
          pw.Text(v, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2a0a12))),
        ]));
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => pw.Container(
        decoration: pw.BoxDecoration(border: pw.Border.all(color: const PdfColor.fromInt(0xFFc9a24b), width: 1.5)),
        padding: const pw.EdgeInsets.all(28),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('PARIS PARADIS', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF6e1224), letterSpacing: 2)),
          pw.Text('$period DIGEST · INVESTOR', style: const pw.TextStyle(fontSize: 10, color: PdfColor.fromInt(0xFF8a6620), letterSpacing: 3)),
          pw.Divider(color: const PdfColor.fromInt(0xFFc9a24b)),
          pw.SizedBox(height: 8),
          row('Run night', '9 of season'),
          row('Revenue (period)', fmtAED(perNight * (period == 'DAILY' ? 1 : period == 'WEEKLY' ? 6 : 26))),
          row('Occupancy', '78% avg'),
          row('Show health', '92%'),
          row('Launch capital recovered', '${((9 / fin.paybackTargetNight) * 100).round()}%'),
          row('Company', '${data.artists.length} artists · ${data.crew.length} crew'),
          row('Payback projection', 'Night ${fin.paybackTargetNight}'),
          pw.SizedBox(height: 14),
          pw.Text('Tracking ahead of plan. No critical incidents. Film engine shipping weekly; reach up 18% w/w. Zero contract or visa risk this fortnight.',
              style: const pw.TextStyle(fontSize: 11, color: PdfColor.fromInt(0xFF2a0a12))),
          pw.Spacer(),
          pw.Text('CONFIDENTIAL · Generated by Paris Paradis OS', style: const pw.TextStyle(fontSize: 8, color: PdfColor.fromInt(0xFF8a7c66))),
        ]),
      ),
    ));
    await Printing.layoutPdf(onLayout: (f) => doc.save(), name: 'ParisParadis_${period}_Digest');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = [
      ('Daily', PhosphorIconsRegular.calendarDot, 'Last night: 84% occ, AED 196k, health 95%.'),
      ('Weekly', PhosphorIconsRegular.calendarBlank, 'Six nights, all above floor. Reach +18%.'),
      ('Monthly', PhosphorIconsRegular.calendarStar, 'Tracking +4% vs plan. Payback by Night 12.'),
    ];
    return ModulePage(
      kicker: 'Investor · Reports',
      title: 'Auto report cards.',
      subtitle: 'Open a digest, export a polished PDF in one tap.',
      child: ListView(children: [
        for (var i = 0; i < cards.length; i++) Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassPanel(corners: true, child: Row(children: [
            Container(width: 46, height: 46, alignment: Alignment.center, decoration: BoxDecoration(
              shape: BoxShape.circle, gradient: RadialGradient(colors: [PP.gold.withValues(alpha: .22), Colors.transparent]), border: Border.all(color: PP.gold.withValues(alpha: .5))),
              child: Icon(cards[i].$2, size: 22, color: PP.goldBright)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${cards[i].$1} digest', style: T.h2.copyWith(fontSize: 19)),
              const SizedBox(height: 2),
              Text(cards[i].$3, style: T.bodyS),
            ])),
            _ExportBtn(onTap: () => _exportPdf(ref, cards[i].$1.toUpperCase())),
          ])).animate().fadeIn(delay: (i * 80).ms, duration: 320.ms).slideY(begin: 0.1, end: 0),
        ),
        const SizedBox(height: 2),
        GlassPanel(child: Row(children: [
          const Icon(PhosphorIconsRegular.info, size: 16, color: PP.muted),
          const SizedBox(width: 10),
          Expanded(child: Text('Reports compose from live store data. Schedule auto-delivery to investors is wired for the backend phase.', style: T.bodyS)),
        ])),
      ]),
    );
  }
}

class _ExportBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _ExportBtn({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: PP.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(20), border: Border.all(color: PP.goldBright.withValues(alpha: .6))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(PhosphorIconsRegular.filePdf, size: 15, color: PP.goldBright),
          const SizedBox(width: 7),
          Text('EXPORT PDF', style: T.caps(9.5, c: PP.goldBright, w: 700, spacing: 0.12)),
        ]),
      ));
}
