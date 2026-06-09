import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/data_source.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../components/glass.dart';
import '../components/showtime_controls.dart';
import 'shared.dart';

Color castColor(String id) {
  const palette = [PP.goldBright, PP.teal, PP.rose, PP.gold, PP.champagne];
  return palette[id.hashCode.abs() % palette.length];
}

class TonightModule extends ConsumerWidget {
  const TonightModule({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataSourceProvider);
    final clock = ref.watch(showClockProvider);
    final t = ref.watch(tonightProvider).valueOrNull;
    final order = clock.runningOrder;

    return ModulePage(
      kicker: 'Tonight · The Calling Console',
      title: t?.phase.label ?? 'Le Préambule',
      subtitle: 'Saturday · ${(t?.show ?? ShowKind.cabaret).label} · 270 seats · Night ${t?.runNight ?? 9} of the run',
      actions: const [ShowtimeToggle()],
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 940;
        final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _ClockCard(t),
          const SizedBox(height: 12),
          Expanded(child: _RunningOrder(order: order, current: t?.currentNumber, elapsed: t?.numberElapsedSec ?? 0)),
        ]);
        final right = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 5, child: _StageMap(number: t?.currentNumber ?? (order.isNotEmpty ? order.first.number : null), data: data)),
          const SizedBox(height: 12),
          Expanded(flex: 4, child: _CueAndCrew(t: t, data: data)),
        ]);
        if (!wide) {
          return ListView(children: [
            _ClockCard(t),
            const SizedBox(height: 12),
            SizedBox(height: 240, child: _StageMap(number: t?.currentNumber ?? (order.isNotEmpty ? order.first.number : null), data: data)),
            const SizedBox(height: 12),
            _CueAndCrew(t: t, data: data),
            const SizedBox(height: 12),
            SizedBox(height: 360, child: _RunningOrder(order: order, current: t?.currentNumber, elapsed: t?.numberElapsedSec ?? 0)),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 5, child: left),
          const SizedBox(width: 12),
          Expanded(flex: 4, child: right),
        ]);
      }),
    );
  }
}

// ── Big live clock + variance + health ─────────────────────────────
class _ClockCard extends StatelessWidget {
  final TonightState? t;
  const _ClockCard(this.t);
  @override
  Widget build(BuildContext context) {
    final elapsed = t?.elapsedSec ?? 0;
    final total = t?.totalSec ?? 9000;
    final remaining = (total - elapsed).clamp(0, total);
    final variance = t?.varianceSec ?? 0;
    final vColor = variance.abs() < 30 ? PP.teal : (variance.abs() < 120 ? PP.gold : PP.burgundy);
    final health = t?.showHealth ?? 1.0;
    return GlassPanel(corners: true, glow: t?.isShowtime ?? false, accent: PP.teal, child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const ShowtimeBadge(),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: vColor.withValues(alpha: .14), borderRadius: BorderRadius.circular(20), border: Border.all(color: vColor.withValues(alpha: .5))),
          child: Text('${variance >= 0 ? 'LATE' : 'EARLY'}  ${fmtSigned(variance)}', style: T.caps(9.5, c: vColor, w: 700, spacing: 0.1)),
        ),
      ]),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ELAPSED', style: T.label),
          Text(fmtClock(Duration(seconds: elapsed)), style: T.display(34, c: PP.champagne, w: 800)),
        ]),
        const SizedBox(width: 26),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('REMAINING', style: T.label),
          Text(fmtClock(Duration(seconds: remaining)), style: T.display(34, c: PP.muted, w: 700)),
        ]),
        const Spacer(),
        if (t?.currentNumber != null)
          Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('NOW', style: T.label),
            Text(t!.currentNumber!.title, style: T.h2.copyWith(fontSize: 22), textAlign: TextAlign.right),
            Text('${t!.currentNumber!.type.label} · ${t!.currentNumber!.castIds.length} on', style: T.bodyXs),
          ])),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Text('SHOW HEALTH', style: T.label),
        const SizedBox(width: 10),
        Expanded(child: MiniBar(value: health, color: health > .8 ? PP.teal : (health > .6 ? PP.gold : PP.burgundy))),
        const SizedBox(width: 10),
        Text('${(health * 100).round()}%', style: T.num(13, c: PP.ink)),
      ]),
      if (t?.activeIncident != null) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: t!.incidentSeverity.color.withValues(alpha: .14), borderRadius: BorderRadius.circular(8), border: Border.all(color: t!.incidentSeverity.color.withValues(alpha: .5))),
          child: Row(children: [
            Icon(Icons.warning_amber_rounded, size: 15, color: t!.incidentSeverity.color),
            const SizedBox(width: 8),
            Expanded(child: Text(t!.activeIncident!, style: T.body(12.5, c: PP.ink))),
            Text('HOLD?', style: T.caps(9, c: t!.incidentSeverity.color, w: 700, spacing: 0.1)),
          ]),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeIn().tint(color: t!.incidentSeverity.color.withValues(alpha: .04)),
      ],
    ]));
  }
}

// ── Running order ─────────────────────────────────────────────────
class _RunningOrder extends StatelessWidget {
  final List<RunEntry> order;
  final ShowNumber? current;
  final int elapsed;
  const _RunningOrder({required this.order, required this.current, required this.elapsed});
  @override
  Widget build(BuildContext context) {
    return Block(
      label: 'Running order · ${order.length} numbers',
      child: Expanded(
        child: ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: order.length,
          itemBuilder: (_, i) {
            final n = order[i].number;
            final isCurrent = current?.id == n.id;
            final isPast = current != null && order.indexWhere((e) => e.number.id == current!.id) > i;
            final blockChange = i == 0 || order[i - 1].number.block != n.block;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (blockChange) Padding(
                padding: const EdgeInsets.fromLTRB(2, 10, 0, 6),
                child: Text('BLOCK ${['I', 'II', 'III'][n.block - 1]}', style: T.caps(9.5, c: PP.gold, w: 700, spacing: 0.2)),
              ),
              _OrderRow(n: n, isCurrent: isCurrent, isPast: isPast, progress: isCurrent && n.durationSec > 0 ? (elapsed / n.durationSec).clamp(0, 1) : 0),
            ]);
          },
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final ShowNumber n;
  final bool isCurrent, isPast;
  final double progress;
  const _OrderRow({required this.n, required this.isCurrent, required this.isPast, required this.progress});
  @override
  Widget build(BuildContext context) {
    final w = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isCurrent ? PP.gold.withValues(alpha: .12) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isCurrent ? n.type.color.withValues(alpha: .5) : PP.hairline),
      ),
      child: Column(children: [
        Row(children: [
          SizedBox(width: 22, child: Text('${n.order}', style: T.num(13, c: isCurrent ? PP.goldBright : PP.dim))),
          if (isPast) const Icon(Icons.check_rounded, size: 13, color: PP.teal) else
            Container(width: 7, height: 7, decoration: BoxDecoration(color: n.type.color.withValues(alpha: isCurrent ? 1 : .5), shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(child: Text(n.title, style: T.body(13.5, c: isPast ? PP.dim : (isCurrent ? PP.champagne : PP.ink), w: isCurrent ? 400 : 300))),
          PPChip(n.type.label, color: n.type.color),
          const SizedBox(width: 8),
          Text(fmtMinSec(n.durationSec), style: T.num(11.5, c: PP.muted)),
        ]),
        if (isCurrent) ...[
          const SizedBox(height: 7),
          MiniBar(value: progress, color: n.type.color, height: 4),
        ],
      ]),
    );
    return isCurrent ? w.animate(onPlay: (c) => c.repeat(reverse: true)).boxShadow(
      begin: BoxShadow(color: n.type.color.withValues(alpha: 0), blurRadius: 0),
      end: BoxShadow(color: n.type.color.withValues(alpha: .25), blurRadius: 18, spreadRadius: -2),
      duration: 1100.ms) : w;
  }
}

// ── Live stage map ────────────────────────────────────────────────
class _StageMap extends StatelessWidget {
  final ShowNumber? number;
  final DataSource data;
  const _StageMap({required this.number, required this.data});
  @override
  Widget build(BuildContext context) {
    return Block(
      label: 'Live Stage Map',
      accent: PP.teal,
      trailing: number != null ? PPChip(number!.title, color: number!.type.color) : null,
      child: Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              gradient: const RadialGradient(center: Alignment(0, -1), radius: 1.3, colors: [Color(0xFF1B0E12), Color(0xFF0A0607)]),
              border: Border.all(color: PP.hairline),
            ),
            child: LayoutBuilder(builder: (context, c) {
              final pts = number?.formation ?? const [];
              return Stack(children: [
                // stage front line
                Positioned(left: 10, right: 10, bottom: 10, child: Container(height: 1, color: PP.gold.withValues(alpha: .3))),
                Positioned(left: 0, right: 0, top: 8, child: Center(child: Text('UPSTAGE', style: T.caps(7.5, c: PP.dim, w: 600, spacing: 0.3)))),
                Positioned(left: 0, right: 0, bottom: 14, child: Center(child: Text('DOWNSTAGE · AUDIENCE', style: T.caps(7.5, c: PP.dim, w: 600, spacing: 0.3)))),
                for (final p in pts)
                  AnimatedPositioned(
                    key: ValueKey(p.castId),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeInOutCubic,
                    left: 16 + p.x * (c.maxWidth - 56),
                    top: 22 + p.y * (c.maxHeight - 70),
                    child: _Dot(id: p.castId, data: data),
                  ),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final String id;
  final DataSource data;
  const _Dot({required this.id, required this.data});
  @override
  Widget build(BuildContext context) {
    final a = data.artistById(id);
    final c = castColor(id);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 24, height: 24, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: .22), border: Border.all(color: c)),
        child: Text(a?.initials ?? '?', style: T.num(9, c: c)),
      ),
    ]);
  }
}

// ── Cue rail + performer tracker ──────────────────────────────────
class _CueAndCrew extends StatelessWidget {
  final TonightState? t;
  final DataSource data;
  const _CueAndCrew({required this.t, required this.data});
  @override
  Widget build(BuildContext context) {
    final cues = t?.cues ?? const [];
    final liveIds = t?.currentNumber?.castIds.toSet() ?? {};
    final standbyIds = t?.nextNumber?.castIds.toSet() ?? {};
    return Block(
      label: 'Cue rail · Performer tracker',
      child: Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (cues.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Standby — cues arm when the number begins.', style: T.bodyS))
          else
            Wrap(spacing: 7, runSpacing: 7, children: [for (final ct in cues) _CueChip(ct.$1, ct.$2)]),
          const SizedBox(height: 12),
          const Hairline(),
          const SizedBox(height: 10),
          Text('PERFORMERS', style: T.label),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final a in data.artists.where((x) => x.discipline != Discipline.musician))
                  _PerfChip(a.initials,
                      liveIds.contains(a.id) ? LiveStatus.live : (standbyIds.contains(a.id) ? LiveStatus.standby : LiveStatus.off)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _CueChip extends StatelessWidget {
  final Cue cue;
  final CueState state;
  const _CueChip(this.cue, this.state);
  @override
  Widget build(BuildContext context) {
    final color = cue.dept.color;
    final go = state == CueState.go;
    final done = state == CueState.done;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: go ? color.withValues(alpha: .22) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: done ? .25 : .6)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(cue.dept.tag, style: T.caps(8.5, c: color.withValues(alpha: done ? .5 : 1), w: 700, spacing: 0.08)),
        const SizedBox(width: 6),
        Text(done ? 'DONE' : (go ? 'GO' : 'STBY'), style: T.caps(8, c: done ? PP.dim : (go ? color : PP.muted), w: 700, spacing: 0.06)),
      ]),
    );
    return go ? chip.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 1, end: 1.06, duration: 400.ms) : chip;
  }
}

class _PerfChip extends StatelessWidget {
  final String initials;
  final LiveStatus status;
  const _PerfChip(this.initials, this.status);
  @override
  Widget build(BuildContext context) {
    final c = switch (status) { LiveStatus.live => PP.teal, LiveStatus.standby => PP.gold, LiveStatus.off => PP.dim };
    return Container(
      width: 30, height: 30, alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: status == LiveStatus.live ? c.withValues(alpha: .2) : Colors.transparent,
        border: Border.all(color: c.withValues(alpha: status == LiveStatus.off ? .3 : .7)),
      ),
      child: Text(initials, style: T.num(9.5, c: status == LiveStatus.off ? PP.dim : c)),
    );
  }
}
