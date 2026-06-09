import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/glass.dart';
import 'shared.dart';

class CastModule extends ConsumerStatefulWidget {
  const CastModule({super.key});
  @override
  ConsumerState<CastModule> createState() => _CastModuleState();
}

class _CastModuleState extends ConsumerState<CastModule> {
  String? _sel;
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final now = DateTime.now();
    final artists = data.artists;
    final men = artists.where((a) => a.isMale && a.discipline == Discipline.dancer).length;
    final women = artists.where((a) => !a.isMale && a.discipline == Discipline.dancer).length;
    final avgReady = artists.map((a) => a.readiness).reduce((a, b) => a + b) / artists.length;

    return ModulePage(
      kicker: 'Cast & People',
      title: 'The company — 23 strong.',
      subtitle: 'Readiness, contracts, visas and the height line, at a glance.',
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 980;
        final cols = c.maxWidth > 1280 ? 4 : (c.maxWidth > 900 ? 3 : (c.maxWidth > 560 ? 2 : 1));
        final grid = GridView.count(
          crossAxisCount: cols, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.7,
          children: [
            for (var i = 0; i < artists.length; i++)
              _ArtistCard(a: artists[i], now: now, selected: _sel == artists[i].id, onTap: () => setState(() => _sel = artists[i].id))
                  .animate().fadeIn(delay: (i * 24).ms, duration: 300.ms),
          ],
        );
        final side = _sel == null
            ? _LineBalance(men: men, women: women, avgReady: avgReady, artists: artists)
            : _ArtistDetail(a: data.artistById(_sel!)!, data: data, now: now, onClose: () => setState(() => _sel = null));
        if (!wide) return ListView(children: [SizedBox(height: 420, child: grid), const SizedBox(height: 12), side]);
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 3, child: grid),
          const SizedBox(width: 12),
          SizedBox(width: 300, child: side),
        ]);
      }),
    );
  }
}

class _ArtistCard extends StatelessWidget {
  final Artist a;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;
  const _ArtistCard({required this.a, required this.now, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final visa = a.daysToVisa(now);
    final visaColor = visa < 7 ? PP.burgundy : (visa < 30 ? PP.gold : PP.teal);
    return GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? PP.goldBright.withValues(alpha: .6) : PP.hairline),
      ),
      child: Row(children: [
        Stack(alignment: Alignment.center, children: [
          ProgressRing(value: a.readiness, size: 46, color: a.injury == InjuryStatus.fit ? PP.teal : a.injury.color, center: a.initials),
        ]),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(children: [
            Flexible(child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.body(13.5, c: PP.champagne))),
            if (a.isCaptain) ...[const SizedBox(width: 4), const Icon(Icons.military_tech, size: 12, color: PP.goldBright)],
          ]),
          Text('${a.discipline.label} · ${a.heightCm}cm', style: T.bodyXs),
          const SizedBox(height: 5),
          Row(children: [
            PPChip(a.injury.label, color: a.injury.color),
            const SizedBox(width: 5),
            PPChip('VISA ${visa}d', color: visaColor),
          ]),
        ])),
      ]),
    ));
  }
}

class _LineBalance extends StatelessWidget {
  final int men, women;
  final double avgReady;
  final List<Artist> artists;
  const _LineBalance({required this.men, required this.women, required this.avgReady, required this.artists});
  @override
  Widget build(BuildContext context) {
    final byDisc = <Discipline, int>{};
    for (final a in artists) {
      byDisc[a.discipline] = (byDisc[a.discipline] ?? 0) + 1;
    }
    return Block(label: 'Company line balance', accent: PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        ProgressRing(value: avgReady, size: 78, color: PP.teal, center: '${(avgReady * 100).round()}%'),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('AVG READINESS', style: T.label),
          const SizedBox(height: 6),
          Text('$men M · $women F', style: T.h2.copyWith(fontSize: 22)),
          Text('dancer line', style: T.bodyXs),
        ]),
      ]),
      const SizedBox(height: 14),
      const Hairline(),
      const SizedBox(height: 12),
      Text('DISCIPLINES', style: T.label),
      const SizedBox(height: 8),
      for (final e in byDisc.entries) ...[
        Row(children: [
          Icon(e.key.icon, size: 14, color: PP.gold),
          const SizedBox(width: 8),
          Expanded(child: Text(e.key.label, style: T.bodyS)),
          Text('${e.value}', style: T.num(13, c: PP.goldBright)),
        ]),
        const SizedBox(height: 6),
      ],
      const SizedBox(height: 6),
      Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: PP.teal.withValues(alpha: .08), borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.teal.withValues(alpha: .3))), child: Row(children: [
        const Icon(Icons.straighten_rounded, size: 15, color: PP.teal),
        const SizedBox(width: 8),
        Expanded(child: Text('Height line reads uniform — men 180cm+, women 170cm+. Couture-ready.', style: T.body(11.5, c: PP.muted))),
      ])),
    ]));
  }
}

class _ArtistDetail extends StatelessWidget {
  final Artist a;
  final DataSource data;
  final DateTime now;
  final VoidCallback onClose;
  const _ArtistDetail({required this.a, required this.data, required this.now, required this.onClose});
  @override
  Widget build(BuildContext context) {
    final numbers = data.numbers.where((n) => n.castIds.contains(a.id)).toList();
    return GlassPanel(corners: true, glow: true, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        ProgressRing(value: a.readiness, size: 54, color: PP.teal, center: a.initials),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a.name, style: T.h2.copyWith(fontSize: 20)),
          Text('${a.discipline.label} · ${a.heightCm}cm', style: T.bodyXs),
        ])),
        GestureDetector(onTap: onClose, child: const Icon(Icons.close_rounded, size: 18, color: PP.muted)),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final l in a.languages) PPChip(l, color: PP.muted),
        for (final s in a.skills) PPChip(s, color: PP.gold),
      ]),
      const SizedBox(height: 12),
      _kv('Salary', 'AED ${a.salary ~/ 1000}k / month'),
      _kv('Contract ends', 'in ${a.daysToContractEnd(now)} days'),
      _kv('Visa expiry', 'in ${a.daysToVisa(now)} days'),
      _kv('Injury', a.injury.label),
      const SizedBox(height: 12),
      Text('APPEARS IN · ${numbers.length} NUMBERS', style: T.label),
      const SizedBox(height: 7),
      Wrap(spacing: 6, runSpacing: 6, children: [for (final n in numbers.take(14)) PPChip('${n.show.label[0]}·${n.title}', color: n.type.color)]),
    ]))).animate(key: ValueKey(a.id)).fadeIn(duration: 280.ms).slideX(begin: 0.06, end: 0);
  }

  Widget _kv(String k, String v) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
        Expanded(child: Text(k, style: T.bodyS)),
        Text(v, style: T.body(13, c: PP.ink)),
      ]));
}
