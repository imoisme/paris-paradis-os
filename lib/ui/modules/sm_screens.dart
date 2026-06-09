import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

// ───────────────── RUNNING ORDER (reorderable) ─────────────────
class SmRunningOrderScreen extends ConsumerStatefulWidget {
  const SmRunningOrderScreen({super.key});
  @override
  ConsumerState<SmRunningOrderScreen> createState() => _SmRunningOrderState();
}

class _SmRunningOrderState extends ConsumerState<SmRunningOrderScreen> {
  List<ShowNumber>? _order;
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    _order ??= data.numbersForShow(ShowKind.cabaret);
    final order = _order!;
    final total = order.fold<int>(0, (s, n) => s + n.durationSec);
    return ModulePage(
      kicker: 'Stage Manager · Running Order',
      title: 'Tonight, in sequence.',
      subtitle: '${order.length} numbers · ${fmtClock(Duration(seconds: total))} stage time · drag to re-order',
      actions: [PPChip('CABARET', color: PP.goldBright, icon: PhosphorIconsRegular.moonStars)],
      child: GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SectionLabel('Running order'),
        const SizedBox(height: 8),
        Expanded(child: ReorderableListView.builder(
          buildDefaultDragHandles: true,
          itemCount: order.length,
          onReorder: (a, b) => setState(() {
            if (b > a) b -= 1;
            final it = order.removeAt(a);
            order.insert(b, it);
          }),
          itemBuilder: (_, i) {
            final n = order[i];
            return Container(
              key: ValueKey(n.id),
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
              child: Row(children: [
                SizedBox(width: 26, child: Text('${i + 1}', style: T.num(14, c: PP.goldBright))),
                Container(width: 7, height: 7, decoration: BoxDecoration(color: n.type.color, shape: BoxShape.circle)),
                const SizedBox(width: 12),
                Expanded(flex: 4, child: Text(n.title, style: T.body(14, c: PP.champagne))),
                Expanded(flex: 2, child: Text('B${n.block}', style: T.bodyXs)),
                PPChip(n.type.label, color: n.type.color),
                const SizedBox(width: 10),
                Text('${n.castIds.length} on', style: T.bodyXs),
                const SizedBox(width: 12),
                Text(fmtMinSec(n.durationSec), style: T.num(12, c: PP.muted)),
                const SizedBox(width: 8),
                const Icon(PhosphorIconsRegular.dotsSixVertical, size: 15, color: PP.dim),
              ]),
            );
          },
        )),
      ])),
    );
  }
}

// ───────────────── CUES ─────────────────
class SmCuesScreen extends ConsumerWidget {
  const SmCuesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final nums = data.numbersForShow(ShowKind.cabaret);
    final totalCues = nums.fold<int>(0, (s, n) => s + n.cues.length);
    return ModulePage(
      kicker: 'Stage Manager · Cues',
      title: 'The cue sheet.',
      subtitle: '$totalCues cues across ${nums.length} numbers · LX · SND · VID · FLY · SFX',
      actions: [
        for (final d in CueDept.values) Padding(padding: const EdgeInsets.only(left: 6), child: PPChip(d.tag, color: d.color)),
      ],
      child: ListView(children: stagger([
        for (final n in nums.take(12)) GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('B${n.block} · ${n.order}', style: T.num(12, c: PP.gold)),
            const SizedBox(width: 10),
            Expanded(child: Text(n.title, style: T.body(14, c: PP.champagne))),
            PPChip(n.type.label, color: n.type.color),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in n.cues) Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: c.dept.color.withValues(alpha: .08), borderRadius: BorderRadius.circular(7), border: Border.all(color: c.dept.color.withValues(alpha: .45))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(c.dept.tag, style: T.caps(9, c: c.dept.color, w: 700, spacing: 0.08)),
                const SizedBox(width: 7),
                Text(c.label, style: T.body(12, c: PP.ink)),
                const SizedBox(width: 7),
                Text('@${c.atSec.toStringAsFixed(0)}s', style: T.num(10, c: PP.muted)),
              ]),
            ),
          ]),
        ])),
      ], step: 40)),
    );
  }
}

// ───────────────── INCIDENTS (form + log) ─────────────────
class SmIncidentsScreen extends ConsumerStatefulWidget {
  const SmIncidentsScreen({super.key});
  @override
  ConsumerState<SmIncidentsScreen> createState() => _SmIncidentsState();
}

class _SmIncidentsState extends ConsumerState<SmIncidentsScreen> {
  final _ctrl = TextEditingController();
  InjuryStatus _sev = InjuryStatus.niggle;
  final _log = <(String, InjuryStatus, String)>[
    ('Quick-change tight — Andrei Volkov, Block II', InjuryStatus.rehab, 'N7 · 22:14'),
    ('Table 14 below min-spend — floor alerted', InjuryStatus.niggle, 'N5 · 21:38'),
    ('Fly cue late — HOLD 20s then cleared', InjuryStatus.niggle, 'N3 · 22:51'),
  ];

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _add() {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() {
      _log.insert(0, (_ctrl.text.trim(), _sev, 'Now'));
      _ctrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      kicker: 'Stage Manager · Incidents',
      title: 'Logged, owned, recovered.',
      subtitle: 'Everything that happens on the deck — captured for the record.',
      child: Cols([
        GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionLabel('Log an incident'),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl, style: T.body(14, c: PP.ink), cursorColor: PP.gold, maxLines: 3,
            decoration: InputDecoration(
              hintText: 'What happened? (number, dept, action taken)…', hintStyle: T.bodyS,
              filled: true, fillColor: PP.noir2.withValues(alpha: .5),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: PP.hairline)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: PP.gold)),
            ),
          ),
          const SizedBox(height: 12),
          Text('SEVERITY', style: T.label),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final s in InjuryStatus.values) GestureDetector(
              onTap: () => setState(() => _sev = s),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: _sev == s ? s.color.withValues(alpha: .2) : Colors.transparent, borderRadius: BorderRadius.circular(18), border: Border.all(color: s.color.withValues(alpha: _sev == s ? .8 : .35))),
                child: Text(s.label, style: T.caps(9.5, c: s.color, w: 600, spacing: 0.08)),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          GestureDetector(onTap: _add, child: Container(
            width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12), alignment: Alignment.center,
            decoration: BoxDecoration(color: PP.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.goldBright.withValues(alpha: .6))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(PhosphorIconsRegular.plusCircle, size: 16, color: PP.goldBright), const SizedBox(width: 8),
              Text('ADD TO LOG', style: T.caps(10.5, c: PP.goldBright, w: 700, spacing: 0.14)),
            ]),
          )),
        ])),
        Block(label: 'Incident log · tonight + history', accent: PP.gold, child: Column(children: [
          for (final e in _log) Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: e.$2.color.withValues(alpha: .08), borderRadius: BorderRadius.circular(8), border: Border.all(color: e.$2.color.withValues(alpha: .35))),
            child: Row(children: [
              Icon(PhosphorIconsRegular.warningCircle, size: 16, color: e.$2.color),
              const SizedBox(width: 11),
              Expanded(child: Text(e.$1, style: T.body(13, c: PP.ink))),
              const SizedBox(width: 8),
              Text(e.$3, style: T.bodyXs),
            ]),
          ),
        ])),
      ], flexes: const [2, 3]),
    );
  }
}

// ───────────────── REPORTS ─────────────────
class SmReportsScreen extends ConsumerWidget {
  const SmReportsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePage(
      kicker: 'Stage Manager · Reports',
      title: 'Post-show, automatically.',
      subtitle: 'The night summarised the moment the curtain falls.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Show length', value: 150, format: (v) => '${(v).toStringAsFixed(0)} min', color: PP.goldBright),
          KpiCard(label: 'Variance vs schedule', value: 42, format: (v) => '+${v.toStringAsFixed(0)}s', color: PP.gold),
          KpiCard(label: 'Holds called', value: 1, format: (v) => v.toInt().toString(), color: PP.teal),
          KpiCard(label: 'Show health', value: 93, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Tonight\'s summary', accent: PP.teal, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Cabaret · Night 9 ran clean. Block II carried +90s from a tight quick-change (Andrei), recovered by the encore. One fly cue late in Block III, HOLD 20s, no audience impact. All 27 numbers landed; 7 acrobatic acts clean. Curtain 23:32.',
              style: T.body(14, c: PP.ink, w: 300)),
          const SizedBox(height: 8),
          Text('— auto-composed from the calling console', style: T.quote(13, c: PP.muted)),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Show-health history', child: PanelTable(
          headers: const ['Night', 'Edition', 'Variance', 'Holds', 'Health'],
          numericFrom: 2,
          rows: const [
            ['N9', 'Cabaret', '+0:42', '1', '93%'],
            ['N8', 'Rouge', '+0:18', '0', '91%'],
            ['N7', 'Cabaret', '+1:30', '0', '88%'],
            ['N6', 'Rouge', '+0:24', '0', '94%'],
            ['N5', 'Cabaret', '+0:36', '1', '90%'],
          ],
        )),
      ]),
    );
  }
}
