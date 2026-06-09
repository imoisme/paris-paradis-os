import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';
import 'shared.dart';

class WardrobeModule extends ConsumerStatefulWidget {
  const WardrobeModule({super.key});
  @override
  ConsumerState<WardrobeModule> createState() => _WardrobeModuleState();
}

class _WardrobeModuleState extends ConsumerState<WardrobeModule> {
  final _checked = <String>{};

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final fullCast = data.numbersForShow(ShowKind.cabaret).where((n) => n.type == NumberType.fullCast).toList();
    final qc = [
      ('Andrei Volkov', 'Smoke & Mirrors → La Machine', 45, 1, true),
      ('Bianca Costa', 'The Turn → Mirage', 90, 1, false),
      ('Mei Lin', 'Doré → Crescendo', 35, 2, true),
      ('Marcus Hale', 'The Letter → Crimson', 120, 1, false),
    ];

    return ModulePage(
      kicker: 'Wardrobe & Props',
      title: 'The unseen craft.',
      subtitle: 'Costumes per edition, quick-change windows, and the act-by-act props check.',
      child: ListView(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: Block(label: 'Quick-change timeline', accent: PP.rose, trailing: PPChip('TIGHT < 60s', color: PP.rose), child: Column(children: [
            for (final q in qc) _QCRow(name: q.$1, route: q.$2, seconds: q.$3, dressers: q.$4),
          ]))),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: Block(label: 'Wardrobe status', accent: PP.gold, child: Column(children: [
            for (final s in [('Costumes ready', '21 / 23', PP.teal), ('In repair', '1', PP.gold), ('At laundry', '1', PP.gold), ('Quick-change pairs', '8', PP.goldBright)])
              Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [
                Expanded(child: Text(s.$1, style: T.bodyS)),
                Text(s.$2, style: T.num(14, c: s.$3)),
              ])),
            const SizedBox(height: 4),
            const Hairline(),
            const SizedBox(height: 8),
            Text('Six editions share one couture DNA — a version per night.', style: T.quote(13, c: PP.muted)),
          ]))),
        ]),
        const SizedBox(height: 12),
        Block(label: 'Costume versions · by edition', child: Column(children: [
          for (final e in [('Cabaret', 'Full couture — the complete statement', PP.goldBright), ('Noir', 'Black, smoke, silver', PP.ink), ('Électrique', 'Light-reactive, modern', PP.teal), ('Doré', 'Gold gala — opulent', PP.gold), ('Rouge', 'Deep red, intimate', PP.rose)])
            Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: e.$3, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 10),
              SizedBox(width: 90, child: Text(e.$1, style: T.body(13, c: PP.champagne))),
              Expanded(child: Text(e.$2, style: T.bodyS)),
              PPChip('v1.2', color: PP.muted),
            ])),
        ])),
        const SizedBox(height: 12),
        Block(label: 'Props pre-show check-in · per act', accent: PP.teal, trailing: Text('${_checked.length} CHECKED', style: T.label), child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final n in fullCast) for (final p in n.props) _PropToggle(
            id: '${n.id}-$p', label: p, act: n.block,
            checked: _checked.contains('${n.id}-$p'),
            onTap: () => setState(() => _checked.contains('${n.id}-$p') ? _checked.remove('${n.id}-$p') : _checked.add('${n.id}-$p')),
          ),
        ])),
      ]),
    );
  }
}

class _QCRow extends StatelessWidget {
  final String name, route;
  final int seconds, dressers;
  const _QCRow({required this.name, required this.route, required this.seconds, required this.dressers});
  @override
  Widget build(BuildContext context) {
    final tight = seconds < 60;
    final color = tight ? PP.rose : PP.teal;
    final w = Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tight ? PP.rose.withValues(alpha: .08) : Colors.transparent,
        borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: .5)),
      ),
      child: Row(children: [
        Container(width: 44, alignment: Alignment.center, child: Column(children: [
          Text('$seconds', style: T.num(18, c: color)),
          Text('SEC', style: T.caps(7, c: PP.muted, w: 600, spacing: 0.1)),
        ])),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: T.body(13.5, c: PP.champagne)),
          Text(route, style: T.bodyXs),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Row(children: [for (var i = 0; i < dressers; i++) const Padding(padding: EdgeInsets.only(left: 2), child: Icon(Icons.person, size: 13, color: PP.gold))]),
          Text('$dressers dresser${dressers > 1 ? 's' : ''}', style: T.caps(7.5, c: PP.muted, w: 600, spacing: 0.06)),
        ]),
      ]),
    );
    return tight ? w.animate(onPlay: (c) => c.repeat(reverse: true)).tint(color: PP.rose.withValues(alpha: .05), duration: 900.ms) : w;
  }
}

class _PropToggle extends StatelessWidget {
  final String id, label;
  final int act;
  final bool checked;
  final VoidCallback onTap;
  const _PropToggle({required this.id, required this.label, required this.act, required this.checked, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: checked ? PP.teal.withValues(alpha: .16) : Colors.transparent,
          borderRadius: BorderRadius.circular(8), border: Border.all(color: checked ? PP.teal.withValues(alpha: .6) : PP.hairline),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: checked ? PP.teal : PP.muted),
          const SizedBox(width: 7),
          Text(label, style: T.body(12, c: checked ? PP.ink : PP.muted)),
          const SizedBox(width: 6),
          Text('A$act', style: T.caps(8, c: PP.dim, w: 600, spacing: 0.06)),
        ]),
      ));
}
