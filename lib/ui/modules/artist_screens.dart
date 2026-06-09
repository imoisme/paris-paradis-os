import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

Artist _me(DataSource data) => data.artistById('a08') ?? data.artists.first; // Bianca Costa

// ───────────────── TODAY ─────────────────
class ArtistTodayScreen extends ConsumerWidget {
  const ArtistTodayScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final me = _me(data);
    final mine = data.numbers.where((n) => n.show == (t?.show ?? ShowKind.cabaret) && n.castIds.contains(me.id)).toList();
    return ModulePage(
      kicker: 'Good evening, ${me.name.split(' ').first}',
      title: 'Tonight is ${(t?.show ?? ShowKind.cabaret).label}.',
      subtitle: 'Company call 17:00 · Half 19:00 · Curtain 21:00',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          InfoCard(label: 'My call', value: '17:00', sub: 'Stage left', color: PP.goldBright, icon: PhosphorIconsRegular.clock),
          InfoCard(label: 'My numbers tonight', value: '${mine.length}', sub: 'across 3 blocks', color: PP.teal, icon: PhosphorIconsRegular.musicNotes),
          _ReadyCard(me: me),
          InfoCard(label: 'Next rehearsal', value: 'Sat 13:00', sub: 'Polish run', color: PP.rose, icon: PhosphorIconsRegular.calendarCheck),
        ])),
        const SizedBox(height: 14),
        Cols([
          Block(label: 'My numbers tonight', accent: PP.gold, child: Column(children: [
            if (mine.isEmpty) Text('You are not cast tonight — enjoy the wings.', style: T.bodyS),
            for (final n in mine) Container(
              margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)),
              child: Row(children: [
                Container(width: 7, height: 7, decoration: BoxDecoration(color: n.type.color, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(child: Text(n.title, style: T.body(13.5, c: PP.champagne))),
                Text('B${n.block}·${n.order}', style: T.bodyXs), const SizedBox(width: 10),
                PPChip(n.type.label, color: n.type.color),
              ]),
            ),
          ])),
          Block(label: 'Notifications', accent: PP.teal, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final s in const [
              ('Director note: hold the final pose one beat longer', PhosphorIconsRegular.note, PP.goldBright),
              ('Wardrobe: fitting for Doré v1.2 tomorrow 14:00', PhosphorIconsRegular.tShirt, PP.rose),
              ('Visa renewal on track — no action needed', PhosphorIconsRegular.identificationCard, PP.teal),
            ]) Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(s.$2, size: 16, color: s.$3), const SizedBox(width: 10), Expanded(child: Text(s.$1, style: T.body(13, c: PP.ink))),
            ])),
          ])),
        ], flexes: const [3, 2]),
      ]),
    );
  }
}

class _ReadyCard extends StatelessWidget {
  final Artist me;
  const _ReadyCard({required this.me});
  @override
  Widget build(BuildContext context) => SizedBox(width: 196, child: GlassPanel(corners: true, child: Row(children: [
        ProgressRing(value: me.readiness, size: 52, color: PP.teal),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('MY READINESS', style: T.label), const SizedBox(height: 4),
          Text(me.injury.label, style: T.body(13, c: me.injury.color)),
        ])),
      ])));
}

// ───────────────── MY NUMBERS ─────────────────
class ArtistNumbersScreen extends ConsumerStatefulWidget {
  const ArtistNumbersScreen({super.key});
  @override
  ConsumerState<ArtistNumbersScreen> createState() => _ArtistNumbersState();
}

class _ArtistNumbersState extends ConsumerState<ArtistNumbersScreen> {
  String? _sel;
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final me = _me(data);
    final mine = data.numbers.where((n) => n.castIds.contains(me.id)).toList();
    _sel ??= mine.isNotEmpty ? mine.first.id : null;
    final cur = mine.where((n) => n.id == _sel).firstOrNull;
    return ModulePage(
      kicker: 'Artist · My Numbers',
      title: '${mine.length} numbers, two worlds.',
      subtitle: 'Everything you dance across Cabaret and Rouge.',
      child: Cols([
        Block(label: 'My repertoire', child: Expanded(child: ListView(children: [
          for (final n in mine) GestureDetector(onTap: () => setState(() => _sel = n.id), child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(color: _sel == n.id ? PP.gold.withValues(alpha: .12) : Colors.transparent, borderRadius: BorderRadius.circular(7), border: Border.all(color: _sel == n.id ? n.type.color.withValues(alpha: .5) : Colors.transparent)),
            child: Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: n.show.color, shape: BoxShape.circle)), const SizedBox(width: 9),
              Expanded(child: Text(n.title, style: T.body(13, c: _sel == n.id ? PP.champagne : PP.ink))),
              Text(n.show.label[0], style: T.caps(9, c: n.show.color, w: 700, spacing: 0.1)),
            ]),
          )),
        ]))),
        cur == null ? const SizedBox() : _NumberDetail(n: cur),
      ], flexes: const [2, 3]),
    );
  }
}

class _NumberDetail extends StatelessWidget {
  final ShowNumber n;
  const _NumberDetail({required this.n});
  @override
  Widget build(BuildContext context) => GlassPanel(corners: true, accent: n.type.color, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [PPChip(n.show.label, color: n.show.color, filled: true), const SizedBox(width: 8), Expanded(child: Text(n.title, style: T.h2.copyWith(fontSize: 22))), PPChip(n.type.label, color: n.type.color)]),
        const SizedBox(height: 4), Text('Block ${n.block} · #${n.order} · ${fmtMinSec(n.durationSec)}', style: T.bodyXs),
        const SizedBox(height: 12),
        AspectRatio(aspectRatio: 16 / 7, child: Container(decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF160A0E), Color(0xFF0A0607)]), borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.hairline)), child: Center(child: Icon(PhosphorIconsRegular.playCircle, size: 38, color: n.type.color)))),
        const SizedBox(height: 12),
        Wrap(spacing: 18, runSpacing: 10, children: [
          _kv('Music', n.music), _kv('Counts', n.counts), _kv('My costume', n.costumeVersion), _kv('Lighting', n.lightingMood),
        ]),
        const SizedBox(height: 12),
        Text('CREATIVE INTENT', style: T.label), const SizedBox(height: 4),
        Text(n.intent, style: T.quote(16, c: PP.goldBright)),
      ])));
  Widget _kv(String l, String v) => SizedBox(width: 170, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.toUpperCase(), style: T.label), const SizedBox(height: 2), Text(v, style: T.body(13, c: PP.ink))]));
}

// ───────────────── SCHEDULE ─────────────────
class ArtistScheduleScreen extends ConsumerWidget {
  const ArtistScheduleScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = [
      ('MON', 'Day off', PP.dim, ''),
      ('TUE', 'Cabaret · Show', PP.goldBright, 'Call 17:00 · Curtain 21:00'),
      ('WED', 'Rouge · Show', PP.rose, 'Call 17:00 · Curtain 21:00'),
      ('THU', 'Cabaret · Show', PP.goldBright, 'Teach 14:00 · Curtain 21:00'),
      ('FRI', 'Rouge · Show', PP.rose, 'Film 16:00 · Curtain 21:00'),
      ('SAT', 'Cabaret · Show', PP.goldBright, 'Polish 13:00 · Curtain 21:00'),
      ('SUN', 'Rouge · Show', PP.rose, 'Curtain 21:00'),
    ];
    return ModulePage(
      kicker: 'Artist · Schedule',
      title: 'My week.',
      subtitle: 'Calls, rehearsals, shows and the one day that\'s yours.',
      child: ListView(children: [
        for (var i = 0; i < week.length; i++) Container(
          margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(gradient: PP.panelGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.hairline)),
          child: Row(children: [
            SizedBox(width: 52, child: Text(week[i].$1, style: T.caps(12, c: week[i].$3, w: 700, spacing: 0.14))),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: week[i].$3, shape: BoxShape.circle)),
            const SizedBox(width: 14),
            Expanded(child: Text(week[i].$2, style: T.body(14, c: PP.champagne))),
            Text(week[i].$4, style: T.bodyXs),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────── WARDROBE ─────────────────
class ArtistWardrobeScreen extends ConsumerWidget {
  const ArtistWardrobeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final me = _me(data);
    final mine = data.numbers.where((n) => n.castIds.contains(me.id)).toList();
    return ModulePage(
      kicker: 'Artist · Wardrobe',
      title: 'My costumes & changes.',
      subtitle: 'A version per edition, and the seconds you have to switch.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'My costumes', value: mine.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright),
          KpiCard(label: 'Quick-changes', value: 3, format: (v) => v.toInt().toString(), color: PP.rose, sub: '1 under 60s'),
          InfoCard(label: 'Next fitting', value: 'Tomorrow', sub: 'Doré v1.2 · 14:00', color: PP.teal, icon: PhosphorIconsRegular.ruler),
        ])),
        const SizedBox(height: 14),
        Block(label: 'My costume versions', child: PanelTable(
          headers: const ['Number', 'Edition', 'Version', 'Status'],
          numericFrom: 99, flex: const [3, 2, 2, 2],
          rows: [for (final n in mine.take(10)) [n.title, n.show.label, n.costumeVersion.split('· ').last, 'Ready']],
        )),
        const SizedBox(height: 14),
        Block(label: 'My quick-changes', accent: PP.rose, child: Column(children: [
          for (final q in const [('Smoke & Mirrors → La Machine', 45, true), ('The Turn → Mirage', 90, false), ('Doré → Crescendo', 35, true)])
            Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(color: (q.$2 < 60 ? PP.rose : PP.teal).withValues(alpha: .1), borderRadius: BorderRadius.circular(8), border: Border.all(color: (q.$2 < 60 ? PP.rose : PP.teal).withValues(alpha: .5))),
              child: Row(children: [
                SizedBox(width: 44, child: Column(children: [Text('${q.$2}', style: T.num(18, c: q.$2 < 60 ? PP.rose : PP.teal)), Text('SEC', style: T.caps(7, c: PP.muted, w: 600, spacing: 0.1))])),
                const SizedBox(width: 12), Expanded(child: Text(q.$1, style: T.body(13.5, c: PP.champagne))),
                if (q.$3) const Icon(PhosphorIconsRegular.person, size: 14, color: PP.gold),
              ])),
        ])),
      ]),
    );
  }
}

// ───────────────── PROFILE ─────────────────
class ArtistProfileScreen extends ConsumerWidget {
  const ArtistProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final me = _me(data);
    final now = DateTime.now();
    return ModulePage(
      kicker: 'Artist · Profile',
      title: me.name,
      subtitle: '${me.discipline.label} · ${me.heightCm}cm · Paris Paradis company',
      child: ListView(children: [
        Cols([
          GlassPanel(corners: true, glow: true, child: Column(children: [
            const SizedBox(height: 4),
            Container(width: 84, height: 84, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0x33C9A24B), Colors.transparent]), border: Border.all(color: PP.gold.withValues(alpha: .6))), child: Text(me.initials, style: T.display(30, c: PP.goldBright, w: 800))),
            const SizedBox(height: 12), Text(me.name, style: T.h2.copyWith(fontSize: 20)),
            Text(me.discipline.label, style: T.bodyS),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final l in me.languages) PPChip(l, color: PP.muted)]),
          ])),
          Column(children: [
            Block(label: 'Measurements & skills', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 24, runSpacing: 10, children: [
                _kv('Height', '${me.heightCm} cm'), _kv('Discipline', me.discipline.label), _kv('Status', me.injury.label),
              ]),
              const SizedBox(height: 12), Text('SKILLS', style: T.label), const SizedBox(height: 7),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final s in me.skills) PPChip(s, color: PP.gold)]),
            ])),
            const SizedBox(height: 12),
            Block(label: 'Contract & documents', accent: PP.teal, child: Column(children: [
              _docRow('Contract', 'Ends in ${me.daysToContractEnd(now)} days', me.daysToContractEnd(now) < 30 ? PP.rose : PP.teal),
              _docRow('Visa', 'Expires in ${me.daysToVisa(now)} days', me.daysToVisa(now) < 30 ? PP.gold : PP.teal),
              _docRow('Salary', 'AED ${me.salary ~/ 1000}k / month', PP.gold),
              _docRow('Housing', 'Allocated · Marina', PP.teal),
            ])),
          ]),
        ], flexes: const [2, 3]),
      ]),
    );
  }
  Widget _kv(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(l.toUpperCase(), style: T.label), const SizedBox(height: 3), Text(v, style: T.body(14, c: PP.champagne))]);
  Widget _docRow(String l, String v, Color c) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
        Icon(PhosphorIconsRegular.fileText, size: 15, color: c), const SizedBox(width: 10), Expanded(child: Text(l, style: T.bodyS)), Text(v, style: T.body(13, c: c)),
      ]));
}
