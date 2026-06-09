import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

class FnbModule extends ConsumerStatefulWidget {
  const FnbModule({super.key});
  @override
  ConsumerState<FnbModule> createState() => _FnbModuleState();
}

class _FnbModuleState extends ConsumerState<FnbModule> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final tables = data.tables;
    final occupied = data.reservations.length;
    final covers = data.reservations.fold<int>(0, (s, r) => s + r.covers);
    final revenue = data.reservations.fold<double>(0, (s, r) => s + r.spend);

    return ModulePage(
      kicker: 'F&B & Floor',
      title: 'The room, served to the show.',
      subtitle: '$occupied/${tables.length} tables · $covers covers · ${fmtAEDk(revenue)} on the floor tonight',
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 900;
        final map = _TableMap(
          tables: tables, data: data, selected: _selected,
          onTap: (id) => setState(() => _selected = id),
        );
        final side = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (_selected != null) ...[_TableDetail(tableId: _selected!, data: data), const SizedBox(height: 12)],
          _ZoneOccupancy(data: data),
          const SizedBox(height: 12),
          Expanded(child: _CourseTiming(t: t)),
        ]);
        if (!wide) {
          return ListView(children: [
            SizedBox(height: 320, child: map),
            const SizedBox(height: 12),
            if (_selected != null) ...[_TableDetail(tableId: _selected!, data: data), const SizedBox(height: 12)],
            _ZoneOccupancy(data: data),
            const SizedBox(height: 12),
            SizedBox(height: 280, child: _CourseTiming(t: t)),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 5, child: map),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: side),
        ]);
      }),
    );
  }
}

Color _tableColor(DataSource data, ReservationTable tbl) {
  final r = data.reservationForTable(tbl.id);
  if (r == null) return PP.dim;
  final min = tbl.zone.minSpend * r.covers;
  if (r.spend < min) return PP.rose; // below min — upsell
  if (tbl.zone == Zone.vip || tbl.zone == Zone.champagneRoom) return PP.teal;
  return PP.goldBright;
}

class _TableMap extends StatelessWidget {
  final List<ReservationTable> tables;
  final DataSource data;
  final String? selected;
  final ValueChanged<String> onTap;
  const _TableMap({required this.tables, required this.data, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Block(
      label: 'Table Map · 270 seats',
      accent: PP.gold,
      trailing: Row(children: [
        _key(PP.goldBright, 'OK'), const SizedBox(width: 8),
        _key(PP.teal, 'VIP'), const SizedBox(width: 8),
        _key(PP.rose, 'Below'), const SizedBox(width: 8), _key(PP.dim, 'Open'),
      ]),
      child: Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              gradient: const RadialGradient(center: Alignment(0, -1), radius: 1.4, colors: [Color(0xFF1B0E12), Color(0xFF090506)]),
              border: Border.all(color: PP.hairline),
            ),
            child: LayoutBuilder(builder: (context, c) {
              return Stack(children: [
                // stage
                Positioned(top: 6, left: c.maxWidth * .25, right: c.maxWidth * .25, child: Container(
                  height: 18, alignment: Alignment.center,
                  decoration: BoxDecoration(color: PP.oxblood.withValues(alpha: .5), borderRadius: BorderRadius.circular(4), border: Border.all(color: PP.gold.withValues(alpha: .4))),
                  child: Text('STAGE', style: T.caps(8, c: PP.goldBright, w: 700, spacing: 0.3)),
                )),
                for (final tbl in tables)
                  Positioned(
                    left: 8 + tbl.x * (c.maxWidth - 40),
                    top: 30 + tbl.y * (c.maxHeight - 50),
                    child: _TableDot(tbl: tbl, color: _tableColor(data, tbl), selected: selected == tbl.id, onTap: () => onTap(tbl.id)),
                  ),
              ]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _key(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4), Text(t, style: T.caps(7.5, c: PP.muted, w: 600, spacing: 0.06)),
      ]);
}

class _TableDot extends StatelessWidget {
  final ReservationTable tbl;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _TableDot({required this.tbl, required this.color, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 26, height: 26, alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: selected ? .4 : .16),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color, width: selected ? 2 : 1),
            boxShadow: selected ? [BoxShadow(color: color.withValues(alpha: .4), blurRadius: 12)] : null,
          ),
          child: Text('${tbl.number}', style: T.num(9, c: color)),
        ),
      );
}

class _TableDetail extends StatelessWidget {
  final String tableId;
  final DataSource data;
  const _TableDetail({required this.tableId, required this.data});
  @override
  Widget build(BuildContext context) {
    final tbl = data.tables.firstWhere((x) => x.id == tableId);
    final r = data.reservationForTable(tableId);
    final min = r != null ? tbl.zone.minSpend * r.covers : tbl.zone.minSpend;
    final below = r != null && r.spend < min;
    return GlassPanel(corners: true, glow: true, accent: below ? PP.rose : PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('TABLE ${tbl.number}', style: T.caps(13, c: PP.champagne, w: 700, spacing: 0.14)),
        const SizedBox(width: 8),
        PPChip(tbl.zone.label, color: tbl.zone.color),
        const Spacer(),
        if (r?.vip ?? false) PPChip('VIP', color: PP.teal, icon: Icons.star_rounded, filled: true),
      ]),
      const SizedBox(height: 10),
      if (r == null)
        Text('Open · ${tbl.seats} seats available', style: T.bodyS)
      else ...[
        Text(r.partyName, style: T.body(15, c: PP.ink)),
        Text('${r.covers} covers · ${r.seated ? 'seated' : 'arriving'}${r.walkIn ? ' · walk-in' : ''}', style: T.bodyXs),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('LIVE SPEND', style: T.label),
            Text(fmtAED(r.spend), style: T.num(20, c: below ? PP.rose : PP.goldBright)),
          ])),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('MIN SPEND', style: T.label),
            Text(fmtAED(min.toDouble()), style: T.num(20, c: PP.muted)),
          ])),
        ]),
        const SizedBox(height: 8),
        MiniBar(value: (r.spend / min).clamp(0, 1.4) / 1.4, color: below ? PP.rose : PP.goldBright),
        if (below) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.trending_up_rounded, size: 14, color: PP.rose),
            const SizedBox(width: 6),
            Text('Below minimum — upsell flagged to floor', style: T.body(12, c: PP.rose)),
          ]),
        ],
      ],
    ]));
  }
}

class _ZoneOccupancy extends StatelessWidget {
  final DataSource data;
  const _ZoneOccupancy({required this.data});
  @override
  Widget build(BuildContext context) {
    return Block(label: 'Occupancy by zone', child: Column(children: [
      for (final z in Zone.values) ...[
        Builder(builder: (_) {
          final zt = data.tables.where((x) => x.zone == z).toList();
          final taken = zt.where((x) => data.reservationForTable(x.id) != null).length;
          final frac = zt.isEmpty ? 0.0 : taken / zt.length;
          return Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
            SizedBox(width: 110, child: Text(z.label, style: T.bodyS)),
            Expanded(child: MiniBar(value: frac, color: z.color)),
            const SizedBox(width: 8),
            Text('$taken/${zt.length}', style: T.num(11.5, c: z.color)),
          ]));
        }),
      ],
    ]));
  }
}

class _CourseTiming extends StatelessWidget {
  final TonightState? t;
  const _CourseTiming({required this.t});
  @override
  Widget build(BuildContext context) {
    // Don't land a main during an intimate solo/vocal/couple number.
    final type = t?.currentNumber?.type;
    final intimate = type == NumberType.solo || type == NumberType.vocal || type == NumberType.couple;
    final interval = t?.phase.isInterval ?? false;
    final courses = [
      ('Canapés & welcome fizz', t?.phase == ShowPhase.preShow, Icons.local_bar_outlined),
      ('Starter service', (t?.phase == ShowPhase.block1) && !intimate, Icons.restaurant_outlined),
      ('Main course', interval || (t?.phase == ShowPhase.block2 && !intimate), Icons.dinner_dining_outlined),
      ('Dessert & coffee', t?.phase == ShowPhase.block3, Icons.cake_outlined),
    ];
    return Block(
      label: 'Course timing · synced to show',
      accent: PP.teal,
      trailing: PPChip(intimate ? 'HOLD · intimate number' : 'CLEAR', color: intimate ? PP.rose : PP.teal),
      child: Expanded(child: SingleChildScrollView(child: Column(children: [
        for (final c in courses)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.$2 ? PP.teal.withValues(alpha: .1) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.$2 ? PP.teal.withValues(alpha: .5) : PP.hairline),
            ),
            child: Row(children: [
              Icon(c.$3, size: 16, color: c.$2 ? PP.teal : PP.muted),
              const SizedBox(width: 10),
              Expanded(child: Text(c.$1, style: T.body(13, c: c.$2 ? PP.ink : PP.muted))),
              Text(c.$2 ? 'SERVE NOW' : 'HOLD', style: T.caps(8.5, c: c.$2 ? PP.teal : PP.dim, w: 700, spacing: 0.1)),
            ]),
          ),
        const SizedBox(height: 4),
        const Hairline(),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.theater_comedy_outlined, size: 15, color: PP.gold),
          const SizedBox(width: 8),
          Expanded(child: Text('Invisible Ensemble: waiters clear on the count — move with the number, never against it.', style: T.body(11.5, c: PP.muted))),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text('Champagne — Laurent-Perrier', style: T.bodyS)),
          Text('42 / 60 btl', style: T.num(12, c: PP.goldBright)),
        ]),
        const SizedBox(height: 5),
        const MiniBar(value: 0.7, color: PP.goldBright),
      ]))),
    );
  }
}
