import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import 'shared.dart';

Color _tableColor(DataSource data, ReservationTable t) {
  final r = data.reservationForTable(t.id);
  if (r == null) return PP.dim;
  if (r.spend < t.zone.minSpend * r.covers) return PP.rose;
  if (t.zone == Zone.vip || t.zone == Zone.champagneRoom) return PP.teal;
  return PP.goldBright;
}

// ───────────────── FLOOR ─────────────────
class FnbFloorScreen extends ConsumerWidget {
  const FnbFloorScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final occupied = data.reservations.length;
    final covers = data.reservations.fold<int>(0, (s, r) => s + r.covers);
    final rev = data.reservations.fold<double>(0, (s, r) => s + r.spend);
    final below = data.reservations.where((r) {
      final t = data.tables.firstWhere((x) => x.id == r.tableId);
      return r.spend < t.zone.minSpend * r.covers;
    }).length;
    return ModulePage(
      kicker: 'F&B · Floor',
      title: 'The room, right now.',
      subtitle: '$occupied/${data.tables.length} tables seated · $covers covers tonight',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'On the floor', value: rev, format: fmtAEDk, color: PP.goldBright),
          KpiCard(label: 'Covers', value: covers.toDouble(), format: (v) => v.toInt().toString(), color: PP.teal),
          KpiCard(label: 'Avg spend/cover', value: covers == 0 ? 0 : rev / covers, format: fmtAED, color: PP.gold),
          KpiCard(label: 'Below min-spend', value: below.toDouble(), format: (v) => v.toInt().toString(), color: below == 0 ? PP.teal : PP.rose, sub: 'upsell flagged'),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Occupancy by zone', child: Column(children: [
          for (final z in Zone.values) Builder(builder: (_) {
            final zt = data.tables.where((x) => x.zone == z).toList();
            final taken = zt.where((x) => data.reservationForTable(x.id) != null).length;
            final zrev = zt.fold<double>(0, (s, x) => s + (data.reservationForTable(x.id)?.spend ?? 0));
            return Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [
              SizedBox(width: 130, child: Text(z.label, style: T.bodyS)),
              SizedBox(width: 70, child: Text('min ${z.minSpend}', style: T.bodyXs)),
              Expanded(child: MiniBar(value: zt.isEmpty ? 0 : taken / zt.length, color: z.color)),
              const SizedBox(width: 10),
              SizedBox(width: 44, child: Text('$taken/${zt.length}', textAlign: TextAlign.right, style: T.num(12, c: z.color))),
              const SizedBox(width: 10),
              SizedBox(width: 64, child: Text(fmtAEDk(zrev), textAlign: TextAlign.right, style: T.num(12, c: PP.gold))),
            ]));
          }),
        ])),
      ]),
    );
  }
}

// ───────────────── TABLE MAP ─────────────────
class FnbMapScreen extends ConsumerStatefulWidget {
  const FnbMapScreen({super.key});
  @override
  ConsumerState<FnbMapScreen> createState() => _FnbMapState();
}

class _FnbMapState extends ConsumerState<FnbMapScreen> {
  String? _sel;
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataSourceProvider);
    return ModulePage(
      kicker: 'F&B · Table Map',
      title: '270 seats, live.',
      subtitle: 'Tap a table — party, spend vs min-spend, server, upsell flag.',
      actions: [
        Legend(PP.goldBright, 'OK'), const SizedBox(width: 8),
        Legend(PP.teal, 'VIP'), const SizedBox(width: 8),
        Legend(PP.rose, 'Below'), const SizedBox(width: 8), Legend(PP.dim, 'Open'),
      ],
      child: Cols([
        GlassPanel(corners: true, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Container(
          decoration: BoxDecoration(gradient: const RadialGradient(center: Alignment(0, -1), radius: 1.4, colors: [Color(0xFF1B0E12), Color(0xFF090506)])),
          child: LayoutBuilder(builder: (context, c) => Stack(children: [
            Positioned(top: 6, left: c.maxWidth * .28, right: c.maxWidth * .28, child: Container(height: 18, alignment: Alignment.center, decoration: BoxDecoration(color: PP.oxblood.withValues(alpha: .5), borderRadius: BorderRadius.circular(4), border: Border.all(color: PP.gold.withValues(alpha: .4))), child: Text('STAGE', style: T.caps(8, c: PP.goldBright, w: 700, spacing: 0.3)))),
            for (final t in data.tables) Positioned(
              left: 8 + t.x * (c.maxWidth - 40), top: 30 + t.y * (c.maxHeight - 50),
              child: GestureDetector(onTap: () => setState(() => _sel = t.id), child: AnimatedContainer(
                duration: const Duration(milliseconds: 180), width: 26, height: 26, alignment: Alignment.center,
                decoration: BoxDecoration(color: _tableColor(data, t).withValues(alpha: _sel == t.id ? .4 : .16), borderRadius: BorderRadius.circular(6), border: Border.all(color: _tableColor(data, t), width: _sel == t.id ? 2 : 1)),
                child: Text('${t.number}', style: T.num(9, c: _tableColor(data, t))),
              )),
            ),
          ])),
        ))),
        _sel == null
            ? GlassPanel(corners: true, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(PhosphorIconsRegular.handTap, size: 30, color: PP.dim), const SizedBox(height: 10), Text('Select a table', style: T.bodyS),
              ])))
            : _detail(data, _sel!),
      ], flexes: const [3, 2]),
    );
  }

  Widget _detail(DataSource data, String id) {
    final t = data.tables.firstWhere((x) => x.id == id);
    final r = data.reservationForTable(id);
    final min = r != null ? t.zone.minSpend * r.covers : t.zone.minSpend;
    final below = r != null && r.spend < min;
    return GlassPanel(corners: true, glow: true, accent: below ? PP.rose : PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Text('TABLE ${t.number}', style: T.caps(14, c: PP.champagne, w: 700, spacing: 0.12)), const SizedBox(width: 8), PPChip(t.zone.label, color: t.zone.color)]),
      const SizedBox(height: 12),
      if (r == null) Text('Open · ${t.seats} seats', style: T.bodyS) else ...[
        Text(r.partyName, style: T.h2.copyWith(fontSize: 20)),
        Text('${r.covers} covers · ${r.seated ? 'seated' : 'arriving'}${r.walkIn ? ' · walk-in' : ''}', style: T.bodyXs),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('LIVE SPEND', style: T.label), Text(fmtAED(r.spend), style: T.num(20, c: below ? PP.rose : PP.goldBright))])),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('MIN SPEND', style: T.label), Text(fmtAED(min.toDouble()), style: T.num(20, c: PP.muted))])),
        ]),
        const SizedBox(height: 8),
        MiniBar(value: (r.spend / min).clamp(0, 1.4) / 1.4, color: below ? PP.rose : PP.goldBright, height: 8),
        const SizedBox(height: 12),
        Row(children: [const Icon(PhosphorIconsRegular.userCircle, size: 15, color: PP.muted), const SizedBox(width: 7), Text('Server · ${['Maya', 'Rashid', 'Lina', 'Omar'][t.number % 4]}', style: T.bodyS)]),
        if (below) ...[const SizedBox(height: 10), Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: PP.rose.withValues(alpha: .12), borderRadius: BorderRadius.circular(8), border: Border.all(color: PP.rose.withValues(alpha: .5))), child: Row(children: [const Icon(PhosphorIconsRegular.trendUp, size: 15, color: PP.rose), const SizedBox(width: 8), Expanded(child: Text('Below minimum — upsell flagged to floor', style: T.body(12, c: PP.rose)))]))],
      ],
    ]));
  }
}

// ───────────────── RESERVATIONS ─────────────────
class FnbReservationsScreen extends ConsumerWidget {
  const FnbReservationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final res = [...data.reservations]..sort((a, b) => b.spend.compareTo(a.spend));
    final walkIns = res.where((r) => r.walkIn).length;
    return ModulePage(
      kicker: 'F&B · Reservations',
      title: 'Tonight\'s book.',
      subtitle: '${res.length} parties · $walkIns walk-ins · sorted by spend',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Reservations', value: res.length.toDouble(), format: (v) => v.toInt().toString(), color: PP.goldBright),
          KpiCard(label: 'Walk-ins', value: walkIns.toDouble(), format: (v) => v.toInt().toString(), color: PP.teal),
          KpiCard(label: 'VIP parties', value: res.where((r) => r.vip).length.toDouble(), format: (v) => v.toInt().toString(), color: PP.rose),
          KpiCard(label: 'Seated', value: res.where((r) => r.seated).length.toDouble(), format: (v) => v.toInt().toString(), color: PP.gold),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Reservations', child: PanelTable(
          headers: const ['Party', 'Table', 'Covers', 'Status', 'Spend'],
          numericFrom: 2,
          flex: const [4, 2, 2, 2, 2],
          rows: [for (final r in res.take(18)) [
            r.partyName + (r.vip ? '  ★' : ''),
            'T${data.tables.firstWhere((t) => t.id == r.tableId).number}',
            '${r.covers}',
            r.seated ? 'Seated' : (r.walkIn ? 'Walk-in' : 'Booked'),
            fmtAEDk(r.spend),
          ]],
        )),
      ]),
    );
  }
}

// ───────────────── SERVICE TIMING ─────────────────
class FnbTimingScreen extends ConsumerWidget {
  const FnbTimingScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(tonightProvider).valueOrNull;
    final type = t?.currentNumber?.type;
    final intimate = type == NumberType.solo || type == NumberType.vocal || type == NumberType.couple;
    final interval = t?.phase.isInterval ?? false;
    final courses = [
      ('Canapés & welcome fizz', t?.phase == ShowPhase.preShow, PhosphorIconsRegular.wine),
      ('Starter service', (t?.phase == ShowPhase.block1) && !intimate, PhosphorIconsRegular.forkKnife),
      ('Main course', interval || (t?.phase == ShowPhase.block2 && !intimate), PhosphorIconsRegular.cookingPot),
      ('Dessert & coffee', t?.phase == ShowPhase.block3, PhosphorIconsRegular.coffee),
    ];
    return ModulePage(
      kicker: 'F&B · Service Timing',
      title: 'Plated to the show.',
      subtitle: 'A main must never land mid-solo. The clock decides.',
      actions: [PPChip(intimate ? 'HOLD · intimate number' : 'CLEAR TO SERVE', color: intimate ? PP.rose : PP.teal)],
      child: ListView(children: [
        Block(label: 'Course timeline · synced to live show clock', accent: PP.teal, child: Column(children: [
          for (final c in courses) Container(
            margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(color: c.$2 ? PP.teal.withValues(alpha: .1) : Colors.transparent, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.$2 ? PP.teal.withValues(alpha: .5) : PP.hairline)),
            child: Row(children: [
              Icon(c.$3, size: 18, color: c.$2 ? PP.teal : PP.muted), const SizedBox(width: 12),
              Expanded(child: Text(c.$1, style: T.body(14, c: c.$2 ? PP.ink : PP.muted))),
              Text(c.$2 ? 'SERVE NOW' : 'HOLD', style: T.caps(9.5, c: c.$2 ? PP.teal : PP.dim, w: 700, spacing: 0.12)),
            ]),
          ),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Invisible Ensemble · waiter choreography', accent: PP.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final s in const [
            ('Clear on the count of 8 — move with the number', PhosphorIconsRegular.musicNotes),
            ('Freeze during solos — become part of the tableau', PhosphorIconsRegular.handPalm),
            ('Champagne procession enters on the Doré gala cue', PhosphorIconsRegular.wine),
          ]) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
            Icon(s.$2, size: 16, color: PP.gold), const SizedBox(width: 10), Expanded(child: Text(s.$1, style: T.body(13, c: PP.ink))),
          ])),
        ])),
      ]),
    );
  }
}

// ───────────────── INVENTORY ─────────────────
class FnbInventoryScreen extends ConsumerWidget {
  const FnbInventoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = [
      ('Laurent-Perrier · Brut', 42, 60, PP.goldBright),
      ('Laurent-Perrier · Rosé', 18, 30, PP.rose),
      ('Dom Pérignon', 9, 16, PP.champagne),
      ('Grey Goose', 24, 36, PP.teal),
      ('Hennessy XO', 14, 24, PP.gold),
      ('Still / sparkling water', 180, 240, PP.muted),
    ];
    return ModulePage(
      kicker: 'F&B · Inventory',
      title: 'The cellar, watched.',
      subtitle: 'Live stock against tonight\'s pace — reorder before the weekend.',
      child: ListView(children: [
        Wrap(spacing: 12, runSpacing: 12, children: stagger([
          KpiCard(label: 'Champagne btl', value: 69, format: (v) => v.toInt().toString(), color: PP.goldBright, sub: 'across labels'),
          KpiCard(label: 'Low-stock lines', value: 1, format: (v) => v.toInt().toString(), color: PP.rose, sub: 'Dom Pérignon'),
          KpiCard(label: 'Champagne Room', value: 16, format: (v) => v.toInt().toString(), sub: 'seats reserved', color: PP.teal),
          KpiCard(label: 'Bar covers/hr', value: 38, format: (v) => v.toInt().toString(), color: PP.gold),
        ])),
        const SizedBox(height: 14),
        Block(label: 'Stock levels', child: Column(children: [
          for (final s in stock) Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
            SizedBox(width: 200, child: Text(s.$1, style: T.bodyS)),
            Expanded(child: MiniBar(value: s.$2 / s.$3, color: s.$2 / s.$3 < .35 ? PP.rose : s.$4, height: 9)),
            const SizedBox(width: 10),
            SizedBox(width: 70, child: Text('${s.$2} / ${s.$3}', textAlign: TextAlign.right, style: T.num(13, c: s.$2 / s.$3 < .35 ? PP.rose : s.$4))),
          ])),
        ])),
      ]),
    );
  }
}
