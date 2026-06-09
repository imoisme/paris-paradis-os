import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

class CanonModule extends ConsumerStatefulWidget {
  const CanonModule({super.key});
  @override
  ConsumerState<CanonModule> createState() => _CanonModuleState();
}

class _CanonModuleState extends ConsumerState<CanonModule> {
  ShowKind _show = ShowKind.cabaret;
  String? _selected;
  bool _compare = false;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final nums = data.numbersForShow(_show);
    _selected ??= nums.first.id;
    final current = nums.firstWhere((n) => n.id == _selected, orElse: () => nums.first);
    // compare counterpart = same block/order in the other show
    final other = data.numbersForShow(_show == ShowKind.cabaret ? ShowKind.rouge : ShowKind.cabaret)
        .firstWhere((n) => n.block == current.block && n.order == current.order, orElse: () => current);

    return ModulePage(
      kicker: 'The Canon · Show Bible',
      title: 'Déjà Vu — one world, six memories.',
      subtitle: '${nums.length} numbers · 3 blocks · the canon every artist reads',
      actions: [
        _ShowToggle(show: _show, onChange: (s) => setState(() { _show = s; _selected = data.numbersForShow(s).first.id; })),
        const SizedBox(width: 10),
        _CompareToggle(on: _compare, onTap: () => setState(() => _compare = !_compare)),
      ],
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 880;
        final tree = _Tree(nums: nums, selected: _selected!, onSelect: (id) => setState(() => _selected = id));
        final detail = _compare
            ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: _Detail(n: current, data: data, compareLabel: _show.label)),
                const SizedBox(width: 12),
                Expanded(child: _Detail(n: other, data: data, compareLabel: other.show.label, dim: true)),
              ])
            : _Detail(n: current, data: data);
        if (!wide) {
          return ListView(children: [SizedBox(height: 240, child: tree), const SizedBox(height: 12), detail]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(width: 280, child: tree),
          const SizedBox(width: 12),
          Expanded(child: detail),
        ]);
      }),
    );
  }
}

class _ShowToggle extends StatelessWidget {
  final ShowKind show;
  final ValueChanged<ShowKind> onChange;
  const _ShowToggle({required this.show, required this.onChange});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: PP.noir2.withValues(alpha: .6), borderRadius: BorderRadius.circular(20), border: Border.all(color: PP.hairline)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final s in ShowKind.values)
            GestureDetector(
              onTap: () => onChange(s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: show == s ? s.color.withValues(alpha: .2) : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                child: Text(s.label, style: T.caps(10, c: show == s ? s.color : PP.dim, w: 700, spacing: 0.1)),
              ),
            ),
        ]),
      );
}

class _CompareToggle extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const _CompareToggle({required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: on ? PP.teal.withValues(alpha: .16) : Colors.transparent,
            borderRadius: BorderRadius.circular(20), border: Border.all(color: on ? PP.teal.withValues(alpha: .6) : PP.hairline)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.compare_arrows_rounded, size: 15, color: on ? PP.teal : PP.muted),
            const SizedBox(width: 6),
            Text('COMPARE', style: T.caps(9.5, c: on ? PP.teal : PP.muted, w: 700, spacing: 0.1)),
          ]),
        ),
      );
}

class _Tree extends StatelessWidget {
  final List<ShowNumber> nums;
  final String selected;
  final ValueChanged<String> onSelect;
  const _Tree({required this.nums, required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    return Block(label: 'Blocks & numbers', child: Expanded(child: ListView(padding: EdgeInsets.zero, children: [
      for (var b = 1; b <= 3; b++) ...[
        Padding(padding: const EdgeInsets.fromLTRB(2, 8, 0, 6), child: Text('BLOCK ${['I', 'II', 'III'][b - 1]} · ${['The Recognition', 'The Turn', 'The Encore'][b - 1]}', style: T.caps(9.5, c: PP.gold, w: 700, spacing: 0.14))),
        for (final n in nums.where((x) => x.block == b))
          GestureDetector(
            onTap: () => onSelect(n.id),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 1),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: selected == n.id ? PP.gold.withValues(alpha: .12) : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: selected == n.id ? n.type.color.withValues(alpha: .5) : Colors.transparent),
              ),
              child: Row(children: [
                SizedBox(width: 18, child: Text('${n.order}', style: T.num(11, c: PP.dim))),
                Container(width: 6, height: 6, decoration: BoxDecoration(color: n.type.color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(n.title, style: T.body(12.5, c: selected == n.id ? PP.champagne : PP.ink))),
              ]),
            ),
          ),
      ],
    ])));
  }
}

class _Detail extends StatelessWidget {
  final ShowNumber n;
  final DataSource data;
  final String? compareLabel;
  final bool dim;
  const _Detail({required this.n, required this.data, this.compareLabel, this.dim = false});
  @override
  Widget build(BuildContext context) {
    final cast = n.castIds.map((id) => data.artistById(id)).whereType<Artist>().toList();
    return GlassPanel(corners: true, accent: n.type.color, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        if (compareLabel != null) PPChip(compareLabel!, color: n.show.color, filled: true),
        if (compareLabel != null) const SizedBox(width: 8),
        Expanded(child: Text(n.title, style: T.h2.copyWith(fontSize: 24, color: dim ? PP.muted : PP.champagne))),
        PPChip(n.type.label, color: n.type.color),
      ]),
      const SizedBox(height: 4),
      Text('Block ${n.block} · #${n.order} · ${fmtMinSec(n.durationSec)}', style: T.bodyXs),
      const SizedBox(height: 12),
      // choreo video placeholder + counts strip
      AspectRatio(
        aspectRatio: 16 / 7,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF160A0E), Color(0xFF0A0607)]),
            borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline),
          ),
          child: Stack(children: [
            Center(child: Icon(Icons.play_circle_outline_rounded, size: 38, color: n.type.color.withValues(alpha: .8))),
            Positioned(left: 10, top: 8, child: Text('CHOREO REFERENCE', style: T.caps(8, c: PP.dim, w: 600, spacing: 0.2))),
            Positioned(left: 0, right: 0, bottom: 0, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: PP.noir.withValues(alpha: .5),
              child: Row(children: [
                for (var i = 0; i < 8; i++) ...[
                  Text('${i + 1}', style: T.num(10, c: i == 0 ? PP.goldBright : PP.dim)),
                  if (i < 7) Expanded(child: Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 4), color: PP.hairline)),
                ],
              ]),
            )),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 18, runSpacing: 10, children: [
        _meta('Music', n.music),
        _meta('Counts', n.counts),
        _meta('Costume', n.costumeVersion),
        _meta('Lighting', n.lightingMood),
      ]),
      const SizedBox(height: 12),
      Text('CAST · ${cast.length}', style: T.label),
      const SizedBox(height: 7),
      Wrap(spacing: 6, runSpacing: 6, children: [for (final a in cast.take(16)) PPChip(a.name.split(' ').first, color: PP.gold)]),
      const SizedBox(height: 12),
      Text('PROPS', style: T.label),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 6, children: [for (final p in n.props) PPChip(p, color: PP.muted, icon: Icons.category_outlined)]),
      const SizedBox(height: 12),
      Text('CREATIVE INTENT', style: T.label),
      const SizedBox(height: 4),
      Text(n.intent, style: T.quote(17, c: PP.goldBright)),
      const SizedBox(height: 14),
      const Hairline(),
      const SizedBox(height: 10),
      Text('THE DROP · VERSION HISTORY', style: T.label),
      const SizedBox(height: 8),
      for (final v in [
        ('v1.2 · current', 'Tightened entrance; added fly cue at bar 17', PP.teal),
        ('v1.1', 'Re-blocked couple lift for sightlines', PP.gold),
        ('v1.0 · premiere', 'Original choreography — opening night', PP.muted),
      ])
        Padding(padding: const EdgeInsets.only(bottom: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(margin: const EdgeInsets.only(top: 4, right: 9), width: 7, height: 7, decoration: BoxDecoration(color: v.$3, shape: BoxShape.circle)),
          Expanded(child: RichText(text: TextSpan(children: [
            TextSpan(text: '${v.$1}  ', style: T.caps(9.5, c: v.$3, w: 700, spacing: 0.08)),
            TextSpan(text: v.$2, style: T.body(12, c: PP.muted)),
          ]))),
        ])),
    ]))).animate(key: ValueKey(n.id + dim.toString())).fadeIn(duration: 300.ms).slideX(begin: 0.04, end: 0);
  }

  Widget _meta(String l, String v) => SizedBox(width: 180, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.toUpperCase(), style: T.label),
        const SizedBox(height: 2),
        Text(v, style: T.body(13, c: PP.ink)),
      ]));
}
