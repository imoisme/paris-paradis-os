import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

class ShowtimeBadge extends ConsumerWidget {
  final bool compact;
  const ShowtimeBadge({super.key, this.compact = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(tonightProvider).valueOrNull?.isShowtime ?? false;
    final color = live ? PP.teal : PP.dim;
    final dot = Container(
      width: 7, height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: live ? PP.teal.withValues(alpha: .12) : Colors.transparent,
        border: Border.all(color: color.withValues(alpha: .5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        live
            ? dot.animate(onPlay: (c) => c.repeat(reverse: true))
                .fade(begin: .3, end: 1, duration: 700.ms)
                .scaleXY(begin: .7, end: 1.25, duration: 700.ms)
            : dot,
        const SizedBox(width: 7),
        Text(live ? 'LIVE · SHOWTIME' : 'STANDBY',
            style: T.caps(9.5, c: color, w: 600, spacing: 0.16)),
      ]),
    );
  }
}

class ShowtimeToggle extends ConsumerWidget {
  const ShowtimeToggle({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(tonightProvider).valueOrNull?.isShowtime ?? false;
    return _SoftButton(
      label: live ? 'END' : 'SHOWTIME',
      icon: live ? Icons.stop_rounded : Icons.play_arrow_rounded,
      accent: live ? PP.burgundy : PP.teal,
      onTap: () => ref.read(showClockProvider).toggleShowtime(),
    );
  }
}

class SpeedSelector extends ConsumerWidget {
  const SpeedSelector({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(tonightProvider).valueOrNull?.speed ?? 8;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: PP.noir2.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PP.hairline),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final s in [1, 8, 60]) _SpeedChip(s, s == speed, () => ref.read(showClockProvider).setSpeed(s)),
      ]),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final int s;
  final bool active;
  final VoidCallback onTap;
  const _SpeedChip(this.s, this.active, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: active ? PP.gold.withValues(alpha: .18) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text('${s}×',
              style: T.caps(10, c: active ? PP.goldBright : PP.dim, w: 600, spacing: 0.1)),
        ),
      );
}

class _SoftButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  const _SoftButton({required this.label, required this.icon, required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: .6)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: accent == PP.burgundy ? PP.rose : PP.teal),
            const SizedBox(width: 6),
            Text(label, style: T.caps(10.5, c: accent == PP.burgundy ? PP.rose : PP.teal, w: 700, spacing: 0.14)),
          ]),
        ),
      );
}
