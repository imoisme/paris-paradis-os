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

// ───────────────── PEOPLE ─────────────────
class HrPeopleScreen extends ConsumerWidget {
  const HrPeopleScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final now = DateTime.now();
    final company = data.artists.fold<int>(0, (s, a) => s + a.salary);
    final crew = data.crew.fold<int>(0, (s, c) => s + c.salary);
    final visaRisk = data.artists.where((a) => a.daysToVisa(now) < 30).length;
    final renewals = data.artists.where((a) => a.daysToContractEnd(now) < 30).length;
    return ModulePage(
      kicker: 'HR · People',
      title: 'The people machine.',
      subtitle: '${data.artists.length} artists · ${data.crew.length} crew · governed, not guessed.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Headcount', value: (data.artists.length + data.crew.length).toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright),
          KpiCard(label: 'Monthly payroll', value: (company + crew).toDouble(), format: fmtAEDk, color: PP.gold),
          KpiCard(label: 'Visa alerts', value: visaRisk.toDouble(), format: (v) => v.toInt().toString(), color: visaRisk == 0 ? PP.teal : PP.gold, sub: '< 30 days'),
          KpiCard(label: 'Renewals due', value: renewals.toDouble(), format: (v) => v.toInt().toString(), color: PP.rose, sub: '< 30 days'),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Roster', child: PanelTable(
          headers: const ['Name', 'Discipline', 'Salary', 'Visa', 'Status'],
          numericFrom: 2, flex: const [3, 2, 2, 1, 2],
          rows: [for (final a in data.artists) [a.name, a.discipline.label, '${a.salary ~/ 1000}k', '${a.daysToVisa(now)}d', a.injury.label]],
        )),
      ]),
    );
  }
}

// ───────────────── CONTRACTS ─────────────────
class HrContractsScreen extends ConsumerWidget {
  const HrContractsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final now = DateTime.now();
    final sorted = [...data.artists]..sort((a, b) => a.daysToContractEnd(now) - b.daysToContractEnd(now));
    return ModulePage(
      kicker: 'HR · Contracts',
      title: '3-month, renewable.',
      subtitle: 'Short terms keep the company fresh, hungry, disciplined.',
      child: ListView(children: [
        Block(label: 'Contracts · soonest first', child: Column(children: [
          for (final a in sorted) Builder(builder: (_) {
            final d = a.daysToContractEnd(now); final c = d < 30 ? PP.rose : (d < 60 ? PP.gold : PP.teal);
            return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
              child: Row(children: [
                Expanded(flex: 3, child: Text(a.name, style: T.body(13.5, c: PP.champagne))),
                Expanded(flex: 2, child: Text(a.discipline.label, style: T.bodyS)),
                Expanded(flex: 2, child: Text('Ends in ${d}d', style: T.body(12.5, c: c))),
                if (d < 30) PPChip('RENEW', color: PP.rose, filled: true) else PPChip('OK', color: PP.teal),
              ]));
          }),
        ])),
      ]),
    );
  }
}

// ───────────────── VISAS ─────────────────
class HrVisasScreen extends ConsumerWidget {
  const HrVisasScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final now = DateTime.now();
    return ModulePage(
      kicker: 'HR · Visas',
      title: 'Traffic-light board.',
      subtitle: 'Work-permit & visa expiry — red under 7 days, amber under 30.',
      actions: [Legend(PP.teal, 'OK'), const SizedBox(width: 8), Legend(PP.gold, '<30d'), const SizedBox(width: 8), Legend(PP.burgundy, '<7d')],
      child: ListView(children: [
        Block(label: 'Visa board', child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final a in data.artists) Builder(builder: (_) {
            final d = a.daysToVisa(now); final c = d < 7 ? PP.burgundy : (d < 30 ? PP.gold : PP.teal);
            return Container(width: 150, padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withValues(alpha: .5))),
              child: Row(children: [
                Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.name.split(' ').first, style: T.body(12.5, c: PP.ink)), Text('${d}d left', style: T.num(10, c: c)),
                ])),
              ]));
          }),
        ])),
      ]),
    );
  }
}

// ───────────────── PAYROLL ─────────────────
class HrPayrollScreen extends ConsumerWidget {
  const HrPayrollScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final fin = ref.watch(financeProvider);
    final byDisc = <Discipline, int>{};
    for (final a in data.artists) {
      byDisc[a.discipline] = (byDisc[a.discipline] ?? 0) + a.salary;
    }
    final company = data.artists.fold<int>(0, (s, a) => s + a.salary);
    final crew = data.crew.fold<int>(0, (s, c) => s + c.salary);
    return ModulePage(
      kicker: 'HR · Payroll',
      title: 'Every salary, mapped.',
      subtitle: 'Company ${fmtAEDk(company.toDouble())} + crew ${fmtAEDk(crew.toDouble())} per month.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Company payroll', value: company.toDouble(), format: fmtAEDk, color: PP.goldBright),
          KpiCard(label: 'Crew payroll', value: crew.toDouble(), format: fmtAEDk, color: PP.gold),
          KpiCard(label: 'Total monthly', value: (company + crew).toDouble(), format: fmtAEDk, color: PP.teal),
          KpiCard(label: 'Steady run', value: fin.monthlyRunSteady.toDouble(), format: fmtAEDk, color: PP.rose),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'By discipline', child: Column(children: [
            for (final e in byDisc.entries) Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [
              Icon(e.key.icon, size: 15, color: PP.gold), const SizedBox(width: 9),
              SizedBox(width: 90, child: Text(e.key.label, style: T.bodyS)),
              Expanded(child: MiniBar(value: e.value / company, color: PP.gold)),
              const SizedBox(width: 10), Text(fmtAEDk(e.value.toDouble()), style: T.num(12, c: PP.goldBright)),
            ])),
          ])),
          Block(label: 'Crew', accent: PP.teal, child: PanelTable(
            headers: const ['Role', 'Name', 'Salary'],
            numericFrom: 2, flex: const [3, 3, 2],
            rows: [for (final c in data.crew) [c.role, c.name, fmtAEDk(c.salary.toDouble())]],
          )),
        ], flexes: const [3, 3]),
      ]),
    );
  }
}

// ───────────────── LOGISTICS ─────────────────
class HrLogisticsScreen extends ConsumerWidget {
  const HrLogisticsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    return ModulePage(
      kicker: 'HR · Logistics',
      title: 'Housed, flown, onboarded.',
      subtitle: 'Accommodation, flights and the joining/leaving checklists.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Housing units', value: data.artists.length.toDouble(), format: (v) => '${v.toInt()}/${data.artists.length}', color: PP.teal),
          KpiCard(label: 'Flights booked', value: data.artists.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright),
          KpiCard(label: 'Onboarding', value: 0, format: (v) => v.toInt().toString(), color: PP.gold, sub: 'pending'),
          KpiCard(label: 'Offboarding', value: 0, format: (v) => v.toInt().toString(), color: PP.rose, sub: 'this month'),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Accommodation & flights', accent: PP.teal, child: Column(children: [
            for (final r in const [
              ('Housing allocated', '23 / 23', PhosphorIconsRegular.house),
              ('Marina cluster', '14 units', PhosphorIconsRegular.buildings),
              ('Downtown cluster', '9 units', PhosphorIconsRegular.buildings),
              ('Relocation flights', '23 booked', PhosphorIconsRegular.airplaneTilt),
            ]) Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
              Icon(r.$3, size: 16, color: PP.teal), const SizedBox(width: 10), Expanded(child: Text(r.$1, style: T.bodyS)), Text(r.$2, style: T.num(13, c: PP.teal)),
            ])),
          ])),
          Block(label: 'Onboarding checklist', accent: PP.gold, child: Column(children: [
            for (final c in const [('Contract signed', true), ('Visa initiated', true), ('Housing keys', true), ('Costume measurements', false), ('Bank & payroll', true), ('Orientation', false)])
              Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
                Icon(c.$2 ? PhosphorIconsRegular.checkCircle : PhosphorIconsRegular.circle, size: 15, color: c.$2 ? PP.teal : PP.muted),
                const SizedBox(width: 10), Expanded(child: Text(c.$1, style: T.body(13, c: c.$2 ? PP.ink : PP.muted))),
              ])),
          ])),
        ], flexes: const [1, 1]),
      ]),
    );
  }
}
