import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../fx/brain_orb.dart';
import '../components/glass.dart';
import 'shared.dart';

class _Insight {
  final String text;
  final Color color;
  final IconData icon;
  _Insight(this.text, this.color, this.icon);
}

/// Rule-based "AI" — reads live state in plain language. Architected so a real
/// model can replace [_insights]/[_draftReport] later without UI changes.
class BrainModule extends ConsumerStatefulWidget {
  const BrainModule({super.key});
  @override
  ConsumerState<BrainModule> createState() => _BrainModuleState();
}

class _BrainModuleState extends ConsumerState<BrainModule> {
  String? _report;

  List<_Insight> _insights() {
    final data = ref.read(dataSourceProvider);
    final t = ref.read(tonightProvider).valueOrNull;
    final now = DateTime.now();
    final out = <_Insight>[];
    if (t != null && t.varianceSec.abs() >= 30) {
      out.add(_Insight('${t.phase.label} running ${fmtSigned(t.varianceSec)} vs schedule', t.varianceSec.abs() > 90 ? PP.gold : PP.teal, Icons.timer_outlined));
    }
    final visas = data.artists.where((a) => a.daysToVisa(now) < 30).length;
    if (visas > 0) out.add(_Insight('$visas visa${visas > 1 ? 's' : ''} expire within 30 days — initiate renewals', visas > 2 ? PP.rose : PP.gold, Icons.assignment_late_outlined));
    final below = data.reservations.where((r) {
      final tbl = data.tables.firstWhere((x) => x.id == r.tableId);
      return r.spend < tbl.zone.minSpend * r.covers;
    }).length;
    if (below > 0) out.add(_Insight('$below table${below > 1 ? 's' : ''} below min-spend — floor nudged to upsell', PP.rose, Icons.table_bar_outlined));
    final acro = data.artists.where((a) => a.discipline == Discipline.acrobat);
    final acroReady = acro.map((a) => a.readiness).reduce((a, b) => a + b) / acro.length;
    out.add(_Insight('Acrobatics readiness ${(acroReady * 100).round()}% — ${acroReady > .9 ? 'show-ready' : 'one more clean'}', acroReady > .9 ? PP.teal : PP.gold, Icons.air_rounded));
    if (t != null) out.add(_Insight('Occupancy ${(t.occupancy * 100).round()}% tonight — weekend pace holding', PP.goldBright, Icons.event_seat_outlined));
    out.add(_Insight('Payback tracking ahead of the Night-${data.finance.paybackTargetNight} projection', PP.teal, Icons.flag_outlined));
    final injured = data.artists.where((a) => a.injury == InjuryStatus.rehab || a.injury == InjuryStatus.out).length;
    if (injured > 0) out.add(_Insight('$injured artist${injured > 1 ? 's' : ''} in rehab — cover via understudy map', PP.gold, Icons.healing_outlined));
    return out;
  }

  void _draft() {
    final data = ref.read(dataSourceProvider);
    final t = ref.read(tonightProvider).valueOrNull;
    final occ = ((t?.occupancy ?? .82) * 100).round();
    final live = fmtAEDk(t?.liveRevenue ?? data.finance.baseRevenueMonthly / 26 * .9);
    setState(() {
      _report = 'PARIS PARADIS — DAILY DIGEST · Night ${t?.runNight ?? 9}\n\n'
          'Tonight\'s ${(t?.show ?? ShowKind.cabaret).label} ran at $occ% occupancy with $live on the floor. '
          'Show health held above ${(((t?.showHealth ?? .9) * 100)).round()}% with ${t?.phase.label ?? 'the run'} the tightest point. '
          'Company readiness is strong; ${data.artists.where((a) => a.daysToVisa(DateTime.now()) < 30).length} visa items flagged for HR. '
          'Payback continues ahead of the Night-${data.finance.paybackTargetNight} projection. '
          'Film unit shipped new reels; reach up week-on-week. No critical incidents.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider) ?? Role.ceo;
    final data = ref.watch(dataSourceProvider);
    ref.watch(tonightProvider); // rebuild on tick
    final insights = _insights();
    final finale = data.numbersForShow(ShowKind.cabaret).firstWhere((n) => n.type == NumberType.fullCast);
    final suggested = data.artists.where((a) => a.discipline == Discipline.dancer && a.readiness > .85).take(6).toList();

    return ModulePage(
      kicker: 'The Brain · AI',
      title: 'Reading the room, in plain language.',
      subtitle: 'Live insight for ${role.label} — rule-based now, model-ready later.',
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 920;
        final orb = Block(label: 'The Brain', accent: PP.teal, child: Column(children: [
          const SizedBox(height: 8),
          const Center(child: BrainOrb(size: 150)),
          const SizedBox(height: 12),
          Text('“Block 2 +90s · 3 visas in 30d · Table 14 below min · Acrobatics 88%.”',
              textAlign: TextAlign.center, style: T.quote(15, c: PP.goldBright)),
          const SizedBox(height: 14),
          GestureDetector(onTap: _draft, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(color: PP.teal.withValues(alpha: .16), borderRadius: BorderRadius.circular(20), border: Border.all(color: PP.teal.withValues(alpha: .6))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.auto_awesome_rounded, size: 15, color: PP.teal),
              const SizedBox(width: 8),
              Text('DRAFT DAILY REPORT', style: T.caps(10, c: PP.teal, w: 700, spacing: 0.12)),
            ]),
          )),
          if (_report != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: PP.noir2.withValues(alpha: .6), borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
              child: Text(_report!, style: T.body(11.5, c: PP.ink)),
            ).animate().fadeIn(duration: 300.ms),
          ],
        ]));

        final feed = Block(label: 'Live insights', accent: PP.gold, child: Expanded(child: SingleChildScrollView(child: Column(children: [
          for (var i = 0; i < insights.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(color: insights[i].color.withValues(alpha: .08), borderRadius: BorderRadius.circular(8), border: Border.all(color: insights[i].color.withValues(alpha: .35))),
              child: Row(children: [
                Icon(insights[i].icon, size: 16, color: insights[i].color),
                const SizedBox(width: 11),
                Expanded(child: Text(insights[i].text, style: T.body(13, c: PP.ink))),
              ]),
            ).animate().fadeIn(delay: (i * 60).ms, duration: 320.ms).slideX(begin: 0.05, end: 0),
          const SizedBox(height: 4),
          const Hairline(),
          const SizedBox(height: 10),
          Row(children: [const Icon(Icons.groups_2_outlined, size: 14, color: PP.gold), const SizedBox(width: 8), Expanded(child: Text('SUGGEST CAST · ${finale.title} (${finale.type.label})', style: T.label))]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final a in suggested) PPChip('${a.name.split(' ').first} ${(a.readiness * 100).round()}%', color: PP.teal)]),
        ]))));

        if (!wide) return ListView(children: [orb, const SizedBox(height: 12), SizedBox(height: 420, child: feed)]);
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 2, child: orb),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: feed),
        ]);
      }),
    );
  }
}
