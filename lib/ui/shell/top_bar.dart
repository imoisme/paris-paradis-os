import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../realtime/show_clock.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/flip_clock.dart';
import '../components/showtime_controls.dart';

class TopBar extends ConsumerWidget {
  final bool dense; // phone
  final VoidCallback? onMenu;
  const TopBar({super.key, this.dense = false, this.onMenu});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(tonightProvider).valueOrNull;
    final role = ref.watch(currentRoleProvider) ?? Role.ceo;
    final show = t?.show ?? ShowKind.cabaret;

    return Container(
      height: 60,
      padding: EdgeInsets.symmetric(horizontal: dense ? 12 : 22),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: PP.hairline)),
        gradient: LinearGradient(colors: [
          PP.noir2.withValues(alpha: .9), PP.noir.withValues(alpha: .6),
        ]),
      ),
      child: Row(children: [
        if (dense && onMenu != null)
          IconButton(onPressed: onMenu, icon: const Icon(Icons.menu_rounded, color: PP.muted)),
        // venue + tonight
        if (!dense) ...[
          Text(t?.show == null ? 'PARIS PARADIS' : 'PARIS PARADIS',
              style: T.caps(13, c: PP.champagne, w: 700, spacing: 0.2)),
          const SizedBox(width: 12),
          Container(width: 1, height: 22, color: PP.hairline),
          const SizedBox(width: 12),
          Row(children: [
            Icon(Icons.nights_stay_outlined, size: 13, color: show.color),
            const SizedBox(width: 6),
            Text('TONIGHT · ${show.label}', style: T.caps(10, c: show.color, w: 600, spacing: 0.16)),
          ]),
        ],
        const Spacer(),
        // flip clock
        if (t != null) FlipClock(time: t.simTime, size: dense ? 16 : 20),
        const SizedBox(width: 14),
        const ShowtimeBadge(),
        if (!dense) ...[
          const SizedBox(width: 12),
          const SpeedSelector(),
          const SizedBox(width: 10),
          const ShowtimeToggle(),
          const SizedBox(width: 14),
          _IconBtn(
            icon: Icons.keyboard_command_key_rounded,
            tip: '⌘K Command',
            onTap: () => ref.read(paletteOpenProvider.notifier).state = true,
          ),
          const SizedBox(width: 4),
          _ActivityBell(feed: t?.feed ?? const []),
          const SizedBox(width: 10),
          _RoleChip(role: role),
        ] else ...[
          const SizedBox(width: 8),
          _IconBtn(icon: Icons.search_rounded, tip: '⌘K', onTap: () => ref.read(paletteOpenProvider.notifier).state = true),
        ],
      ]),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String tip;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.tip, required this.onTap});
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: PP.hairline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: PP.muted),
          ),
        ),
      );
}

class _ActivityBell extends StatelessWidget {
  final List<ActivityEvent> feed;
  const _ActivityBell({required this.feed});
  @override
  Widget build(BuildContext context) {
    final n = feed.length;
    return Tooltip(
      message: feed.isEmpty ? 'Activity' : feed.first.text,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: PP.hairline), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.notifications_none_rounded, size: 16, color: PP.muted),
        ),
        if (n > 0)
          Positioned(
            right: -2, top: -2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: PP.teal, shape: BoxShape.circle),
              child: Text('$n', style: T.num(8, c: PP.noir)),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: .5, end: 1, duration: 900.ms),
          ),
      ]),
    );
  }
}

class _RoleChip extends ConsumerWidget {
  final Role role;
  const _RoleChip({required this.role});
  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
        onTap: () {
          ref.read(currentRoleProvider.notifier).state = null;
          context.go('/');
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: PP.gold.withValues(alpha: .1),
            border: Border.all(color: PP.hairlineStrong),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.person_outline_rounded, size: 14, color: PP.goldBright),
            const SizedBox(width: 7),
            Text(role.label.toUpperCase(), style: T.caps(9.5, c: PP.goldBright, w: 600, spacing: 0.12)),
            const SizedBox(width: 6),
            const Icon(Icons.unfold_more_rounded, size: 13, color: PP.muted),
          ]),
        ),
      );
}
