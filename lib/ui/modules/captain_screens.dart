import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';
import 'shared.dart';

// ───────────────── HOME ─────────────────
class CaptainHomeScreen extends ConsumerWidget {
  const CaptainHomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final ready = data.artists.map((a) => a.readiness).reduce((a, b) => a + b) / data.artists.length;
    final niggles = data.artists.where((a) => a.injury != InjuryStatus.fit).toList();
    return ModulePage(
      kicker: 'Company Captain · Home',
      title: 'Hold the line.',
      subtitle: 'The company\'s shape, today\'s plan, and what needs your eye.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Company readiness', value: ready * 100, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
          KpiCard(label: 'Fully fit', value: data.artists.where((a) => a.injury == InjuryStatus.fit).length.toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright, sub: 'of ${data.artists.length}'),
          KpiCard(label: 'On watch', value: niggles.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.gold, sub: 'niggle/rehab'),
          InfoCard(label: 'Today', value: 'Polish run', sub: '13:00 · full company', color: PP.rose, icon: PhosphorIconsRegular.calendarCheck),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Today\'s rehearsal plan', accent: PP.gold, child: Column(children: [
            for (final p in const [
              ('13:00', 'Warm-up & company class', PhosphorIconsRegular.personSimpleRun),
              ('13:45', 'Clean: Block II finale', PhosphorIconsRegular.broom),
              ('14:30', 'Polish: couple features', PhosphorIconsRegular.heart),
              ('15:15', 'Acrobatic safety run', PhosphorIconsRegular.firstAid),
              ('16:00', 'Notes & reset', PhosphorIconsRegular.notePencil),
            ]) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
              SizedBox(width: 48, child: Text(p.$1, style: T.num(12, c: PP.gold))),
              Icon(p.$3, size: 15, color: PP.muted), const SizedBox(width: 10),
              Expanded(child: Text(p.$2, style: T.body(13, c: PP.ink))),
            ])),
          ])),
          Block(label: 'Alerts', accent: PP.rose, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final a in niggles) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
              Icon(PhosphorIconsRegular.firstAidKit, size: 15, color: a.injury.color), const SizedBox(width: 10),
              Expanded(child: Text('${a.name} — ${a.injury.label}', style: T.body(13, c: PP.ink))),
              PPChip('cover', color: PP.gold),
            ])),
            if (niggles.isEmpty) Text('Company fully fit.', style: T.bodyS),
          ])),
        ], flexes: const [3, 2]),
      ]),
    );
  }
}

// ───────────────── READINESS ─────────────────
class CaptainReadinessScreen extends ConsumerWidget {
  const CaptainReadinessScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final artists = data.artists.where((a) => a.discipline != Discipline.musician).toList();
    return ModulePage(
      kicker: 'Company Captain · Readiness',
      title: 'Every body, every number.',
      subtitle: 'Readiness rings across the company — spot the soft spots.',
      child: ListView(children: [
        Block(label: 'Company readiness rings', child: Wrap(spacing: 16, runSpacing: 16, alignment: WrapAlignment.start, children: [
          for (final a in artists) SizedBox(width: 84, child: Column(children: [
            ProgressRing(value: a.readiness, size: 56, color: a.injury == InjuryStatus.fit ? PP.teal : a.injury.color, center: a.initials),
            const SizedBox(height: 6),
            Text(a.name.split(' ').first, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.bodyXs),
          ])),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Readiness by discipline', accent: PP.teal, child: Column(children: [
          for (final d in Discipline.values.where((d) => d != Discipline.musician)) Builder(builder: (_) {
            final grp = artists.where((a) => a.discipline == d).toList();
            final avg = grp.isEmpty ? 0.0 : grp.map((a) => a.readiness).reduce((a, b) => a + b) / grp.length;
            return Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [
              Icon(d.icon, size: 15, color: PP.gold), const SizedBox(width: 10),
              SizedBox(width: 90, child: Text(d.label, style: T.bodyS)),
              Expanded(child: MiniBar(value: avg, color: avg > .9 ? PP.teal : PP.gold, height: 8)),
              const SizedBox(width: 10), Text('${(avg * 100).round()}%', style: T.num(12, c: PP.goldBright)),
            ]));
          }),
        ])),
      ]),
    );
  }
}

// ───────────────── COVERAGE ─────────────────
class CaptainCoverageScreen extends ConsumerWidget {
  const CaptainCoverageScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    // Build a simple understudy matrix for featured (couple/solo) numbers.
    final featured = data.numbersForShow(ShowKind.cabaret).where((n) => n.type == NumberType.couple || n.type == NumberType.solo).take(8).toList();
    final dancers = data.artists.where((a) => a.discipline == Discipline.dancer).toList();
    String understudy(ShowNumber n, int i) {
      final pool = dancers.where((d) => !n.castIds.contains(d.id)).toList();
      return pool.isEmpty ? '—' : pool[(n.order + i) % pool.length].name.split(' ').first;
    }
    return ModulePage(
      kicker: 'Company Captain · Coverage',
      title: 'No number goes dark.',
      subtitle: 'Understudy matrix — gaps flagged in red before they bite.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Featured numbers', value: featured.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright),
          KpiCard(label: 'Covered', value: featured.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.teal, sub: 'all'),
          KpiCard(label: 'Coverage gaps', value: 1, format: (v) => v.toInt().toString(), color: PP.rose, sub: 'acro · 1 deep'),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Understudy matrix', child: PanelTable(
          headers: const ['Number', 'Type', 'Lead', '1st cover', '2nd cover'],
          numericFrom: 99, flex: const [3, 2, 2, 2, 2],
          rows: [for (final n in featured) [
            n.title, n.type.label,
            data.artistById(n.castIds.first)?.name.split(' ').first ?? '—',
            understudy(n, 1), understudy(n, 2),
          ]],
        )),
        const SizedBox(height: 12),
        GlassPanel(child: Row(children: [
          const Icon(PhosphorIconsRegular.warningCircle, size: 16, color: PP.rose), const SizedBox(width: 10),
          Expanded(child: Text('Acrobatic solo on the silk is only one-deep — prioritise training a second cover this block.', style: T.body(13, c: PP.ink))),
        ])),
      ]),
    );
  }
}
