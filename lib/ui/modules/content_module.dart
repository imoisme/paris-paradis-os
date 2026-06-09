import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/count_up.dart';
import '../components/glass.dart';
import 'shared.dart';

class ContentModule extends ConsumerWidget {
  const ContentModule({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assets = [
      ('Launch Trailer', 'Cabaret', PP.goldBright, Icons.movie_creation_outlined, '1 film'),
      ('Noir — reel set', 'Noir', PP.ink, Icons.video_library_outlined, '6 reels'),
      ('Rouge — portraits', 'Rouge', PP.rose, Icons.portrait_outlined, '24 stills'),
      ('Doré gala BTS', 'Doré', PP.gold, Icons.theaters_outlined, '3 films'),
      ('Électrique teaser', 'Électrique', PP.teal, Icons.flash_on_outlined, '4 reels'),
      ('Sponsor co-brand', 'Laurent-Perrier', PP.champagne, Icons.local_bar_outlined, '2 films'),
    ];
    final campaign = [
      ('Teaser', 'Mon–Tue', 0.9, PP.gold),
      ('Reveal', 'Wed–Thu', 0.6, PP.goldBright),
      ('Launch', 'Fri–Sun', 0.3, PP.rose),
    ];

    return ModulePage(
      kicker: 'Content & Film',
      title: 'Cinema, not clips.',
      subtitle: 'The in-house engine: shot, cut and pushed — every block a content machine.',
      actions: [PPChip('AED 300k SEASON BUDGET', color: PP.gold, icon: Icons.movie_outlined)],
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          _tile('Total reach · w', 1840000, (v) => fmtM(v), PP.goldBright, '+18% w/w'),
          _tile('Engagement rate', 7.4, (v) => '${v.toStringAsFixed(1)}%', PP.teal, 'reels'),
          _tile('Content → bookings', 312, (v) => v.toInt().toString(), PP.rose, 'attributed covers'),
          _tile('Assets this season', 41, (v) => v.toInt().toString(), PP.gold, 'films + stills'),
        ], step: 50)),
        const SizedBox(height: 12),
        Block(label: 'Asset library · by edition', child: LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth > 900 ? 3 : (c.maxWidth > 560 ? 2 : 1);
          return GridView.count(
            crossAxisCount: cols, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 3.4,
            children: [for (final a in assets) _AssetCard(a)],
          );
        })),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Block(label: 'Campaign calendar · weekly', accent: PP.gold, child: Column(children: [
            for (final c in campaign) Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
              SizedBox(width: 70, child: Text(c.$1, style: T.body(13, c: PP.champagne))),
              SizedBox(width: 70, child: Text(c.$2, style: T.bodyXs)),
              Expanded(child: MiniBar(value: c.$3, color: c.$4)),
            ])),
            const SizedBox(height: 4),
            const Hairline(),
            const SizedBox(height: 8),
            Text('Editions refresh like fashion seasons — a built-in PR calendar all year.', style: T.quote(12.5, c: PP.muted)),
          ]))),
          const SizedBox(width: 12),
          Expanded(child: Block(label: 'The flywheel', accent: PP.teal, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final s in ['Film drives reach', 'Reach drives bookings', 'Bookings fund the next edition', 'The next edition feeds new film'])
              Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
                const Icon(Icons.arrow_forward_rounded, size: 14, color: PP.teal),
                const SizedBox(width: 9),
                Expanded(child: Text(s, style: T.bodyS)),
              ])),
            const SizedBox(height: 4),
            Text('The content pays for the marketing it replaces.', style: T.quote(13.5, c: PP.goldBright)),
          ]))),
        ]),
      ]),
    );
  }

  Widget _tile(String l, double v, String Function(double) f, Color c, String sub) =>
      SizedBox(width: 196, child: GlassPanel(corners: true, child: StatTile(label: l, value: v, format: f, color: c, sub: sub)));
}

class _AssetCard extends StatelessWidget {
  final (String, String, Color, IconData, String) a;
  const _AssetCard(this.a);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.hairline)),
        child: Row(children: [
          Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(
            shape: BoxShape.circle, gradient: RadialGradient(colors: [a.$3.withValues(alpha: .22), Colors.transparent]), border: Border.all(color: a.$3.withValues(alpha: .5))),
            child: Icon(a.$4, size: 18, color: a.$3)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(a.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.body(13.5, c: PP.champagne)),
            Text('${a.$2} · ${a.$5}', style: T.bodyXs),
          ])),
          const Icon(Icons.play_circle_outline_rounded, size: 18, color: PP.muted),
        ]),
      );
}
