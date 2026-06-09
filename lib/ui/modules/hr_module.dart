import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/count_up.dart';
import '../components/glass.dart';
import 'shared.dart';

class HrModule extends ConsumerWidget {
  const HrModule({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final now = DateTime.now();
    final artists = data.artists;
    final visaRisk = artists.where((a) => a.daysToVisa(now) < 30).toList()..sort((a, b) => a.daysToVisa(now) - b.daysToVisa(now));
    final renewals = artists.where((a) => a.daysToContractEnd(now) < 30).toList();

    // payroll by discipline
    final byDisc = <Discipline, int>{};
    for (final a in artists) {
      byDisc[a.discipline] = (byDisc[a.discipline] ?? 0) + a.salary;
    }
    final crewTotal = data.crew.fold<int>(0, (s, c) => s + c.salary);
    final companyTotal = artists.fold<int>(0, (s, a) => s + a.salary);

    return ModulePage(
      kicker: 'HR & Management',
      title: 'The people machine.',
      subtitle: 'Contracts, visas, payroll and accommodation — governed, not guessed.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          _tile('Company payroll', companyTotal.toDouble(), fmtAEDk, PP.goldBright, '23 artists'),
          _tile('Crew payroll', crewTotal.toDouble(), fmtAEDk, PP.gold, '6 crew'),
          _tile('Visa alerts', visaRisk.length.toDouble(), (v) => v.toInt().toString(), visaRisk.isEmpty ? PP.teal : PP.gold, '< 30 days'),
          _tile('Renewals due', renewals.length.toDouble(), (v) => v.toInt().toString(), PP.rose, '< 30 days'),
        ], step: 50)),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: Block(label: 'Visa & work-permit board', accent: PP.gold, trailing: Row(children: [
            _key(PP.teal, 'OK'), const SizedBox(width: 8), _key(PP.gold, '<30d'), const SizedBox(width: 8), _key(PP.burgundy, '<7d'),
          ]), child: Wrap(spacing: 7, runSpacing: 7, children: [
            for (final a in artists) Builder(builder: (_) {
              final d = a.daysToVisa(now);
              final c = d < 7 ? PP.burgundy : (d < 30 ? PP.gold : PP.teal);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(7), border: Border.all(color: c.withValues(alpha: .5))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(a.name.split(' ').first, style: T.body(11.5, c: PP.ink)),
                  Text('${d}d', style: T.num(11, c: c)),
                ]),
              );
            }),
          ]))),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: Block(label: 'Renewal alerts', accent: PP.rose, child: Column(children: [
            if (renewals.isEmpty) Text('No renewals inside 30 days.', style: T.bodyS),
            for (final a in renewals) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
              const Icon(Icons.event_repeat_rounded, size: 14, color: PP.rose),
              const SizedBox(width: 8),
              Expanded(child: Text(a.name, style: T.bodyS)),
              Text('${a.daysToContractEnd(now)}d', style: T.num(12, c: PP.rose)),
            ])),
            const SizedBox(height: 4),
            const Hairline(),
            const SizedBox(height: 8),
            Text('3-month renewable terms keep the company fresh, hungry, disciplined.', style: T.quote(12.5, c: PP.muted)),
          ]))),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Block(label: 'Payroll by discipline', child: Column(children: [
            for (final e in byDisc.entries) Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
              SizedBox(width: 90, child: Text(e.key.label, style: T.bodyS)),
              Expanded(child: MiniBar(value: e.value / companyTotal, color: PP.gold)),
              const SizedBox(width: 8),
              Text(fmtAEDk(e.value.toDouble()), style: T.num(12, c: PP.goldBright)),
            ])),
          ]))),
          const SizedBox(width: 12),
          Expanded(child: Block(label: 'Accommodation · flights · onboarding', accent: PP.teal, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final r in [('Housing units allocated', '23 / 23'), ('Flights booked (relocation)', '23'), ('Pending onboardings', '0'), ('Offboardings this month', '0')])
              Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
                Expanded(child: Text(r.$1, style: T.bodyS)),
                Text(r.$2, style: T.num(13, c: PP.teal)),
              ])),
            const SizedBox(height: 4),
            const Hairline(),
            const SizedBox(height: 8),
            Text('ONBOARDING CHECKLIST', style: T.label),
            const SizedBox(height: 6),
            for (final c in [('Contract signed', true), ('Visa initiated', true), ('Housing keys', true), ('Costume measurements', false)])
              Padding(padding: const EdgeInsets.only(bottom: 5), child: Row(children: [
                Icon(c.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: c.$2 ? PP.teal : PP.muted),
                const SizedBox(width: 8),
                Text(c.$1, style: T.body(12, c: c.$2 ? PP.ink : PP.muted)),
              ])),
          ]))),
        ]),
      ]),
    );
  }

  Widget _tile(String l, double v, String Function(double) f, Color c, String sub) =>
      SizedBox(width: 196, child: GlassPanel(corners: true, child: StatTile(label: l, value: v, format: f, color: c, sub: sub)));
  Widget _key(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4), Text(t, style: T.caps(7.5, c: PP.muted, w: 600, spacing: 0.06)),
      ]);
}
