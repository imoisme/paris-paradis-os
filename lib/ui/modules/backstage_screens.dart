import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';
import 'shared.dart';

const _qc = [
  ('Andrei Volkov', 'Smoke & Mirrors → La Machine', 45, 1),
  ('Bianca Costa', 'The Turn → Mirage', 90, 1),
  ('Mei Lin', 'Doré → Crescendo', 35, 2),
  ('Marcus Hale', 'The Letter → Crimson', 120, 1),
];

// ───────────────── HOME ─────────────────
class BackstageHomeScreen extends ConsumerWidget {
  const BackstageHomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePage(
      kicker: 'Backstage · Home',
      title: 'The unseen craft.',
      subtitle: 'Tonight\'s wardrobe board, quick-change risk, and prep status.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Costumes ready', value: 21, format: (v) => '${v.toInt()}/23', color: PP.teal),
          KpiCard(label: 'In repair / laundry', value: 2, format: (v) => v.toInt().toString(), color: PP.gold),
          KpiCard(label: 'Tight quick-changes', value: 2, format: (v) => v.toInt().toString(), color: PP.rose, sub: '< 60s'),
          KpiCard(label: 'Props checked in', value: 0, format: (v) => v.toInt().toString(), color: PP.muted, sub: 'pre-show'),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Tonight\'s alerts', accent: PP.rose, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final a in const [
              ('Andrei QC #1 — 45s window, station 3 ready', PhosphorIconsRegular.timer, PP.rose),
              ('Dom Pérignon prop — verify before Doré', PhosphorIconsRegular.wine, PP.gold),
              ('Doré v1.2 gold cape — pressed & hung', PhosphorIconsRegular.checkCircle, PP.teal),
            ]) Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
              Icon(a.$2, size: 16, color: a.$3), const SizedBox(width: 10), Expanded(child: Text(a.$1, style: T.body(13, c: PP.ink))),
            ])),
          ])),
          Block(label: 'Station status', accent: PP.teal, child: Column(children: [
            for (final s in const [('Station 1 · Stage L', 'Ready'), ('Station 2 · Stage R', 'Ready'), ('Station 3 · QC fast', 'Armed'), ('Make-up room', 'Open')])
              Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
                const Icon(PhosphorIconsRegular.checkCircle, size: 15, color: PP.teal), const SizedBox(width: 10),
                Expanded(child: Text(s.$1, style: T.bodyS)), Text(s.$2, style: T.caps(9, c: PP.teal, w: 600, spacing: 0.1)),
              ])),
          ])),
        ], flexes: const [3, 2]),
      ]),
    );
  }
}

// ───────────────── QUICK-CHANGES ─────────────────
class BackstageQuickChangesScreen extends ConsumerWidget {
  const BackstageQuickChangesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePage(
      kicker: 'Backstage · Quick-Changes',
      title: 'Seconds that decide the show.',
      subtitle: 'Every change, the window, the dressers — red when it\'s tight.',
      child: ListView(children: stagger([
        for (final q in _qc) Builder(builder: (_) {
          final tight = q.$3 < 60; final c = tight ? PP.rose : PP.teal;
          return GlassPanel(corners: true, accent: c, child: Row(children: [
            Container(width: 64, alignment: Alignment.center, child: Column(children: [
              Text('${q.$3}', style: T.display(28, c: c, w: 800)), Text('SECONDS', style: T.caps(7.5, c: PP.muted, w: 600, spacing: 0.1)),
            ])),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(q.$1, style: T.h2.copyWith(fontSize: 18)), const SizedBox(height: 2),
              Text(q.$2, style: T.bodyS),
              const SizedBox(height: 8),
              MiniBar(value: (q.$3 / 120).clamp(0, 1), color: c, height: 6),
            ])),
            const SizedBox(width: 16),
            Column(children: [
              Row(children: [for (var i = 0; i < q.$4; i++) const Padding(padding: EdgeInsets.only(left: 2), child: Icon(PhosphorIconsRegular.person, size: 16, color: PP.gold))]),
              const SizedBox(height: 4), Text('${q.$4} dresser${q.$4 > 1 ? 's' : ''}', style: T.bodyXs),
            ]),
          ]));
        }),
      ], step: 60)),
    );
  }
}

// ───────────────── COSTUMES ─────────────────
class BackstageCostumesScreen extends ConsumerWidget {
  const BackstageCostumesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final artists = data.artists.where((a) => a.discipline != Discipline.musician).take(12).toList();
    return ModulePage(
      kicker: 'Backstage · Costumes',
      title: 'Artist × edition matrix.',
      subtitle: 'Versions, repairs and laundry — the whole wardrobe at a glance.',
      child: ListView(children: [
        Block(label: 'Costume versions · by edition', child: PanelTable(
          headers: const ['Edition', 'Wardrobe signature', 'Version', 'Status'],
          numericFrom: 99, flex: const [2, 4, 2, 2],
          rows: const [
            ['Cabaret', 'Full couture — complete statement', 'v1.2', 'Ready'],
            ['Noir', 'Black, smoke, silver', 'v1.1', 'Ready'],
            ['Électrique', 'Light-reactive, modern', 'v1.2', 'Repair (1)'],
            ['Doré', 'Gold gala — opulent', 'v1.2', 'Ready'],
            ['Rouge', 'Deep red, intimate', 'v1.1', 'Laundry (1)'],
          ],
        )),
        const SizedBox(height: 14),
        Block(label: 'By artist', accent: PP.teal, child: PanelTable(
          headers: const ['Artist', 'Discipline', 'Pieces', 'Fittings due'],
          numericFrom: 2, flex: const [3, 2, 2, 2],
          rows: [for (final a in artists) [a.name, a.discipline.label, '${4 + (a.heightCm % 3)}', a.id == 'a14' ? 'Tomorrow' : '—']],
        )),
      ]),
    );
  }
}

// ───────────────── PROPS (check-in) ─────────────────
class BackstagePropsScreen extends ConsumerStatefulWidget {
  const BackstagePropsScreen({super.key});
  @override
  ConsumerState<BackstagePropsScreen> createState() => _PropsState();
}

class _PropsState extends ConsumerState<BackstagePropsScreen> {
  final _checked = <String>{};
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final byBlock = <int, List<(String, String)>>{1: [], 2: [], 3: []};
    for (final n in data.numbersForShow(ShowKind.cabaret)) {
      for (final p in n.props) {
        byBlock[n.block]!.add(('${n.id}-$p', p));
      }
    }
    final total = byBlock.values.fold<int>(0, (s, l) => s + l.length);
    return ModulePage(
      kicker: 'Backstage · Props',
      title: 'Pre-show check-in.',
      subtitle: 'Tap to confirm every prop, act by act. ${_checked.length}/$total checked.',
      child: ListView(children: [
        for (final b in [1, 2, 3]) ...[
          Block(label: 'Act $b · ${byBlock[b]!.length} props', accent: b == 1 ? PP.gold : (b == 2 ? PP.rose : PP.teal), child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final p in byBlock[b]!) GestureDetector(
              onTap: () => setState(() => _checked.contains(p.$1) ? _checked.remove(p.$1) : _checked.add(p.$1)),
              child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: _checked.contains(p.$1) ? PP.teal.withValues(alpha: .16) : Colors.transparent, borderRadius: BorderRadius.circular(8), border: Border.all(color: _checked.contains(p.$1) ? PP.teal.withValues(alpha: .6) : PP.hairline)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(_checked.contains(p.$1) ? PhosphorIconsRegular.checkCircle : PhosphorIconsRegular.circle, size: 15, color: _checked.contains(p.$1) ? PP.teal : PP.muted),
                  const SizedBox(width: 7), Text(p.$2, style: T.body(12.5, c: _checked.contains(p.$1) ? PP.ink : PP.muted)),
                ])),
            ),
          ])),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }
}

// ───────────────── MAKE-UP ─────────────────
class BackstageMakeupScreen extends ConsumerWidget {
  const BackstageMakeupScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final looks = [
      ('Cabaret', 'Gold leaf · sharp wing · nude lip', PP.goldBright),
      ('Noir', 'Smoked eye · pale skin · oxblood lip', PP.ink),
      ('Électrique', 'UV-reactive liner · chrome highlight', PP.teal),
      ('Doré', 'Full gold · gem accents · gloss', PP.gold),
      ('Rouge', 'Crimson lip · soft smoke · dewy', PP.rose),
    ];
    return ModulePage(
      kicker: 'Backstage · Make-up',
      title: 'A face per world.',
      subtitle: 'The look book — one signature per edition.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Looks defined', value: 5, format: (v) => v.toInt().toString(), color: PP.goldBright, sub: 'one per edition'),
          KpiCard(label: 'Chair time', value: 35, format: (v) => '${v.toInt()} min', color: PP.teal, sub: 'avg / artist'),
          KpiCard(label: 'Artists in chair', value: 23, format: (v) => v.toInt().toString(), color: PP.rose),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Look book · by edition', child: Column(children: [
          for (final l in looks) Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.hairline)),
            child: Row(children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: l.$3, borderRadius: BorderRadius.circular(3))), const SizedBox(width: 14),
              SizedBox(width: 90, child: Text(l.$1, style: T.body(14, c: PP.champagne))),
              Expanded(child: Text(l.$2, style: T.bodyS)),
              const Icon(PhosphorIconsRegular.paintBrush, size: 16, color: PP.muted),
            ]),
          ),
        ])),
      ]),
    );
  }
}
