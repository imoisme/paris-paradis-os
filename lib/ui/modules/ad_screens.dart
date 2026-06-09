import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import '../shell/nav.dart';
import 'shared.dart';

// ───────────────── OVERVIEW (command dashboard) ─────────────────
class AdOverviewScreen extends ConsumerWidget {
  const AdOverviewScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final fin = ref.watch(financeProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final ready = data.artists.map((a) => a.readiness).reduce((a, b) => a + b) / data.artists.length;
    final jumps = ['ad_canon', 'ad_castbuilder', 'ad_cast', 'ad_showrun', 'ad_cockpit', 'ad_content', 'ad_notes', 'brain'];
    return ModulePage(
      kicker: 'Art Director · Overview',
      title: 'The whole room, one head.',
      subtitle: 'Tonight\'s status, the company, the numbers — your command deck.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          InfoCard(label: 'Tonight', value: (t?.show ?? ShowKind.cabaret).label, color: PP.goldBright, sub: t?.phase.label ?? 'Pre-show', icon: PhosphorIconsRegular.moonStars),
          KpiCard(label: 'Company readiness', value: ready * 100, format: (v) => '${v.toStringAsFixed(0)}%', color: PP.teal),
          KpiCard(label: 'Revenue tonight', value: t?.liveRevenue ?? fin.baseRevenueMonthly / 26 * .8, format: fmtAEDk, color: PP.gold),
          KpiCard(label: 'Run night', value: (t?.runNight ?? 9).toDouble(), format: (v) => 'N${v.toInt()}', color: PP.rose),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'Company readiness', accent: PP.teal, child: SizedBox(height: 150, child: Center(child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            ProgressRing(value: ready, size: 96, color: PP.teal, center: '${(ready * 100).round()}%'),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('${data.artists.length} ARTISTS', style: T.label),
              const SizedBox(height: 4),
              Text('Couture-ready', style: T.h2.copyWith(fontSize: 20)),
              const SizedBox(height: 6),
              Row(children: [const Icon(PhosphorIconsRegular.checkCircle, size: 14, color: PP.teal), const SizedBox(width: 6), Text('Height line uniform', style: T.bodyXs)]),
            ]),
          ])))),
          Block(label: 'Top Brain insights', accent: PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final s in const [
              ('Block 2 +90s tonight — tighten the transformable showpiece', PP.gold),
              ('3 visas expire within 30 days — nudge HR', PP.rose),
              ('Acrobatics readiness 88% — one more clean run', PP.teal),
            ]) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(margin: const EdgeInsets.only(top: 5, right: 9), width: 7, height: 7, decoration: BoxDecoration(color: s.$2, shape: BoxShape.circle)),
              Expanded(child: Text(s.$1, style: T.body(13, c: PP.ink))),
            ])),
          ])),
        ], flexes: const [1, 1]),
        const SizedBox(height: 14),
        Block(label: 'Jump to', child: Wrap(spacing: 10, runSpacing: 10, children: [
          for (final id in jumps) _Jump(screen: screenById(id), onTap: () => context.go('/home/$id')),
        ])),
      ]),
    );
  }
}

class _Jump extends StatelessWidget {
  final AppScreen screen;
  final VoidCallback onTap;
  const _Jump({required this.screen, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Container(
        width: 150, padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.hairline)),
        child: Row(children: [
          Icon(screen.icon, size: 18, color: PP.goldBright),
          const SizedBox(width: 10),
          Expanded(child: Text(screen.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.body(12.5, c: PP.ink))),
          const Icon(PhosphorIconsRegular.arrowRight, size: 13, color: PP.muted),
        ]),
      ));
}

// ───────────────── CAST BUILDER (drag & drop) ─────────────────
class CastBuilderScreen extends ConsumerStatefulWidget {
  const CastBuilderScreen({super.key});
  @override
  ConsumerState<CastBuilderScreen> createState() => _CastBuilderState();
}

class _CastBuilderState extends ConsumerState<CastBuilderScreen> {
  final Set<String> _assigned = {};
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final pool = data.artists.where((a) => a.discipline != Discipline.musician).toList();
    final assigned = pool.where((a) => _assigned.contains(a.id)).toList();
    final men = assigned.where((a) => a.isMale).length;
    final women = assigned.where((a) => !a.isMale).length;
    final avgH = assigned.isEmpty ? 0.0 : assigned.map((a) => a.heightCm).reduce((a, b) => a + b) / assigned.length;
    final avgR = assigned.isEmpty ? 0.0 : assigned.map((a) => a.readiness).reduce((a, b) => a + b) / assigned.length;
    final hasAcro = assigned.any((a) => a.discipline == Discipline.acrobat);
    final hasSinger = assigned.any((a) => a.discipline == Discipline.singer);

    return ModulePage(
      kicker: 'Art Director · Cast Builder',
      title: 'Build the number.',
      subtitle: 'Drag artists onto the stage — the line balances itself in real time.',
      child: Cols([
        Block(label: 'Available · ${pool.length - assigned.length}', child: Expanded(child: SingleChildScrollView(child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final a in pool.where((x) => !_assigned.contains(x.id)))
            Draggable<String>(
              data: a.id,
              feedback: _chip(a, dragging: true),
              childWhenDragging: Opacity(opacity: .3, child: _chip(a)),
              child: GestureDetector(onTap: () => setState(() => _assigned.add(a.id)), child: _chip(a)),
            ),
        ])))),
        Column(children: [
          Expanded(child: DragTarget<String>(
            onAcceptWithDetails: (d) => setState(() => _assigned.add(d.data)),
            builder: (_, cand, __) => Container(
              decoration: BoxDecoration(
                color: cand.isNotEmpty ? PP.gold.withValues(alpha: .08) : null,
                borderRadius: BorderRadius.circular(PP.r),
                border: Border.all(color: cand.isNotEmpty ? PP.goldBright.withValues(alpha: .6) : PP.hairline),
              ),
              child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SectionLabel('In this number', color: PP.goldBright),
                const SizedBox(height: 10),
                if (assigned.isEmpty)
                  Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(PhosphorIconsRegular.usersFour, size: 34, color: PP.dim),
                    const SizedBox(height: 10),
                    Text('Drag artists here to cast the number', style: T.bodyS),
                  ])))
                else Expanded(child: SingleChildScrollView(child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final a in assigned) GestureDetector(onTap: () => setState(() => _assigned.remove(a.id)), child: _chip(a, removable: true)),
                ]))),
              ])),
            ),
          )),
          const SizedBox(height: 12),
          GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SectionLabel('Line balance', color: PP.teal),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _stat('On stage', '${assigned.length}', PP.goldBright)),
              Expanded(child: _stat('Men / Women', '$men / $women', PP.gold)),
              Expanded(child: _stat('Avg height', '${avgH.toStringAsFixed(0)}cm', PP.teal)),
              Expanded(child: _stat('Readiness', '${(avgR * 100).toStringAsFixed(0)}%', PP.rose)),
            ]),
            const SizedBox(height: 12),
            Text('M / F BALANCE', style: T.label),
            const SizedBox(height: 6),
            MiniBar(value: assigned.isEmpty ? 0 : men / assigned.length, color: PP.gold, height: 8),
            const SizedBox(height: 12),
            Row(children: [
              _gap('Acrobatic act', hasAcro),
              const SizedBox(width: 10),
              _gap('Vocal lead', hasSinger),
              const SizedBox(width: 10),
              _gap('Both genders', men > 0 && women > 0),
            ]),
          ])),
        ]),
      ], flexes: const [2, 3]),
    );
  }

  Widget _chip(Artist a, {bool dragging = false, bool removable = false}) => Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: dragging ? PP.gold.withValues(alpha: .3) : PP.noir2.withValues(alpha: .7),
            borderRadius: BorderRadius.circular(20), border: Border.all(color: a.isMale ? PP.teal.withValues(alpha: .6) : PP.rose.withValues(alpha: .6)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 22, height: 22, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: (a.isMale ? PP.teal : PP.rose).withValues(alpha: .2)), child: Text(a.initials, style: T.num(8.5, c: a.isMale ? PP.teal : PP.rose))),
            const SizedBox(width: 7),
            Text(a.name.split(' ').first, style: T.body(12, c: PP.ink)),
            Text(' ${a.heightCm}', style: T.num(10, c: PP.muted)),
            if (removable) ...[const SizedBox(width: 6), const Icon(PhosphorIconsRegular.x, size: 12, color: PP.muted)],
          ]),
        ),
      );
  Widget _stat(String l, String v, Color c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.toUpperCase(), style: T.label), const SizedBox(height: 4), Text(v, style: T.num(20, c: c)),
      ]);
  Widget _gap(String l, bool ok) => Expanded(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: (ok ? PP.teal : PP.burgundy).withValues(alpha: .12), borderRadius: BorderRadius.circular(8), border: Border.all(color: (ok ? PP.teal : PP.burgundy).withValues(alpha: .5))),
        child: Row(children: [
          Icon(ok ? PhosphorIconsRegular.checkCircle : PhosphorIconsRegular.warningCircle, size: 14, color: ok ? PP.teal : PP.rose),
          const SizedBox(width: 6),
          Expanded(child: Text(l, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.bodyXs)),
        ]),
      ));
}

// ───────────────── CREATIVE NOTES ─────────────────
class CreativeNotesScreen extends ConsumerStatefulWidget {
  const CreativeNotesScreen({super.key});
  @override
  ConsumerState<CreativeNotesScreen> createState() => _CreativeNotesState();
}

class _CreativeNotesState extends ConsumerState<CreativeNotesScreen> {
  final _ctrl = TextEditingController();
  String _to = 'Whole company';
  final _sent = <(String, String, String)>[
    ('Whole company', 'Block II finale — sharper unison on the count of 5. Watch sightlines.', '2h ago'),
    ('Bianca Costa', 'The Turn solo — hold the final pose one beat longer. It lands.', 'Yesterday'),
    ('Acrobats', 'Silk entrance — rig check earlier, you\'re rushing the catch.', 'Yesterday'),
  ];
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final recipients = ['Whole company', 'Acrobats', 'Singers', ...data.artists.take(8).map((a) => a.name)];
    return ModulePage(
      kicker: 'Art Director · Creative Notes',
      title: 'Direction, on the record.',
      subtitle: 'Notes to artists and numbers — they see them in their app.',
      child: Cols([
        GlassPanel(corners: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionLabel('Compose'),
          const SizedBox(height: 12),
          Text('TO', style: T.label),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: PP.noir2.withValues(alpha: .5), borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
            child: DropdownButton<String>(
              value: _to, isExpanded: true, underline: const SizedBox(), dropdownColor: PP.noir2,
              style: T.body(13, c: PP.ink), icon: const Icon(PhosphorIconsRegular.caretDown, size: 14, color: PP.muted),
              items: [for (final r in recipients) DropdownMenuItem(value: r, child: Text(r, style: T.body(13, c: PP.ink)))],
              onChanged: (v) => setState(() => _to = v ?? _to),
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: _ctrl, maxLines: 4, style: T.body(14, c: PP.ink), cursorColor: PP.gold, decoration: InputDecoration(
            hintText: 'Your note…', hintStyle: T.bodyS, filled: true, fillColor: PP.noir2.withValues(alpha: .5),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: PP.hairline)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: PP.gold)),
          )),
          const SizedBox(height: 12),
          GestureDetector(onTap: () { if (_ctrl.text.trim().isEmpty) return; setState(() { _sent.insert(0, (_to, _ctrl.text.trim(), 'Now')); _ctrl.clear(); }); }, child: Container(
            width: double.infinity, alignment: Alignment.center, padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: PP.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.goldBright.withValues(alpha: .6))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(PhosphorIconsRegular.paperPlaneTilt, size: 15, color: PP.goldBright), const SizedBox(width: 8), Text('SEND NOTE', style: T.caps(10.5, c: PP.goldBright, w: 700, spacing: 0.14))]),
          )),
        ])),
        Block(label: 'Sent · ${_sent.length}', accent: PP.gold, child: Column(children: [
          for (final n in _sent) Container(
            margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(PhosphorIconsRegular.userCircle, size: 15, color: PP.goldBright), const SizedBox(width: 7),
                Text(n.$1, style: T.caps(10, c: PP.goldBright, w: 600, spacing: 0.1)),
                const Spacer(), Text(n.$3, style: T.bodyXs),
              ]),
              const SizedBox(height: 6),
              Text(n.$2, style: T.body(13, c: PP.ink)),
            ]),
          ),
        ])),
      ], flexes: const [2, 3]),
    );
  }
}
