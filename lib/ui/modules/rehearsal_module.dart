import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';
import 'shared.dart';

class RehearsalModule extends ConsumerWidget {
  const RehearsalModule({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final week = [
      ('MON', 'Dark · Maintenance', PP.dim, [('10:00', 'Stage & rig maintenance'), ('14:00', 'Wardrobe repairs')]),
      ('TUE', 'Cabaret · Show', PP.goldBright, [('17:00', 'Company call'), ('19:00', 'Half'), ('21:00', 'Curtain')]),
      ('WED', 'Rouge · Show', PP.rose, [('15:00', 'Clean: Block II'), ('17:00', 'Company call'), ('21:00', 'Curtain')]),
      ('THU', 'Cabaret · Show', PP.goldBright, [('14:00', 'Teach: new finale'), ('21:00', 'Curtain')]),
      ('FRI', 'Rouge · Show', PP.rose, [('16:00', 'Film: reels'), ('21:00', 'Curtain')]),
      ('SAT', 'Cabaret · Show', PP.goldBright, [('13:00', 'Polish run'), ('21:00', 'Curtain · full house')]),
      ('SUN', 'Rouge · Show', PP.rose, [('21:00', 'Curtain')]),
    ];
    final numbers = data.numbersForShow(ShowKind.cabaret).take(6).toList();

    return ModulePage(
      kicker: 'Rehearsal & Schedule',
      title: 'Teach → clean → polish.',
      subtitle: 'The week programmed — calls, rehearsals, filming and Monday maintenance.',
      actions: [PPChip('AUTO CALL SHEET', color: PP.gold, icon: Icons.print_outlined)],
      child: ListView(children: [
        SizedBox(
          height: 196,
          child: Row(children: [
            for (var i = 0; i < week.length; i++) Expanded(child: Padding(
              padding: EdgeInsets.only(right: i < 6 ? 8 : 0),
              child: _DayCard(week[i]),
            )),
          ]),
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Block(label: 'Number progress · teach → clean → polish', child: Column(children: [
            for (final n in numbers) Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [
              SizedBox(width: 130, child: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.bodyS)),
              Expanded(child: _TCP(stage: (n.order % 3))),
            ])),
          ]))),
          const SizedBox(width: 12),
          Expanded(child: Block(label: 'Attendance · this week', accent: PP.teal, child: Column(children: [
            for (final r in [('Full company calls', '6 / 6', PP.teal), ('On-time rate', '96%', PP.teal), ('Lateness flags', '2', PP.gold), ('Absences (excused)', '1', PP.gold)])
              Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
                Expanded(child: Text(r.$1, style: T.bodyS)),
                Text(r.$2, style: T.num(14, c: r.$3)),
              ])),
          ]))),
        ]),
        const SizedBox(height: 12),
        Block(label: 'Readiness heatmap · last 6 weeks', accent: PP.gold, child: _Heatmap()),
      ]),
    );
  }
}

class _DayCard extends StatelessWidget {
  final (String, String, Color, List<(String, String)>) d;
  const _DayCard(this.d);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.hairline)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d.$1, style: T.caps(11, c: d.$3, w: 700, spacing: 0.16)),
          const SizedBox(height: 2),
          Text(d.$2, style: T.bodyXs),
          const SizedBox(height: 8),
          Container(height: 1, color: PP.hairline),
          const SizedBox(height: 8),
          for (final e in d.$4) Padding(padding: const EdgeInsets.only(bottom: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.$1, style: T.num(8.5, c: PP.gold)),
            const SizedBox(width: 5),
            Expanded(child: Text(e.$2, style: T.body(9.5, c: PP.muted))),
          ])),
        ]),
      );
}

class _TCP extends StatelessWidget {
  final int stage; // 0 teach,1 clean,2 polish
  const _TCP({required this.stage});
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(child: MiniBar(value: i <= stage ? 1 : (i == stage + 1 ? .4 : 0), color: [PP.gold, PP.goldBright, PP.teal][i], height: 7)),
          if (i < 2) const SizedBox(width: 5),
        ],
        const SizedBox(width: 8),
        Text(['Teach', 'Clean', 'Polish'][stage], style: T.caps(8, c: PP.muted, w: 600, spacing: 0.08)),
      ]);
}

class _Heatmap extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rows = ['Dancers', 'Acrobats', 'Singers', 'Full cast'];
    return Column(children: [
      for (var r = 0; r < rows.length; r++) Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
        SizedBox(width: 90, child: Text(rows[r], style: T.bodyS)),
        for (var w = 0; w < 6; w++) Expanded(child: Container(
          height: 22, margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: _cell(r, w), borderRadius: BorderRadius.circular(3),
            border: Border.all(color: PP.hairline),
          ),
        )),
        const SizedBox(width: 8),
        Text('wk1→6', style: T.bodyXs),
      ])),
    ]);
  }

  Color _cell(int r, int w) {
    final v = (0.55 + (w * 0.07) + (r * 0.03)).clamp(0.0, 1.0);
    return Color.lerp(PP.burgundy.withValues(alpha: .4), PP.teal, v)!.withValues(alpha: .55);
  }
}
