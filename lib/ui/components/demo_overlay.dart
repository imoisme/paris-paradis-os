import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../demo/demo_director.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Floating "Investor Demo" control + lower-third caption. Mounted above the
/// router so it rides over every screen, including the role-picker.
class DemoOverlay extends ConsumerWidget {
  const DemoOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(demoActiveProvider);
    final caption = ref.watch(demoCaptionProvider);
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Stack(children: [
          // lower-third caption
          if (active && caption != null)
            Positioned(
              left: 0, right: 0, bottom: 92,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    key: ValueKey(caption),
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                    decoration: BoxDecoration(
                      color: PP.noir.withValues(alpha: .72),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: PP.hairlineStrong),
                      boxShadow: [BoxShadow(color: PP.gold.withValues(alpha: .12), blurRadius: 24, spreadRadius: -6)],
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 7, height: 7, decoration: const BoxDecoration(color: PP.teal, shape: BoxShape.circle))
                          .animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: .3, end: 1, duration: 800.ms),
                      const SizedBox(width: 12),
                      Text(caption, style: T.quote(20, c: PP.champagne)),
                    ]),
                  ).animate(key: ValueKey(caption)).fadeIn(duration: 400.ms).slideY(begin: 0.4, end: 0),
                ),
              ),
            ),
          // floating button
          Positioned(
            right: 22, bottom: 22,
            child: _DemoButton(active: active),
          ),
        ]),
      ),
    );
  }
}

class _DemoButton extends ConsumerWidget {
  final bool active;
  const _DemoButton({required this.active});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dir = ref.read(demoDirectorProvider);
    return GestureDetector(
      onTap: dir.toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: active
              ? [PP.burgundy.withValues(alpha: .9), PP.oxblood.withValues(alpha: .9)]
              : [PP.gold.withValues(alpha: .22), PP.oxblood.withValues(alpha: .4)]),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: active ? PP.rose.withValues(alpha: .6) : PP.goldBright.withValues(alpha: .6)),
          boxShadow: [BoxShadow(color: (active ? PP.rose : PP.gold).withValues(alpha: .25), blurRadius: 22, spreadRadius: -4)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 18, color: active ? PP.rose : PP.goldBright),
          const SizedBox(width: 8),
          Text(active ? 'STOP DEMO' : 'INVESTOR DEMO', style: T.caps(11, c: active ? PP.rose : PP.goldBright, w: 700, spacing: 0.16)),
          if (active) ...[
            const SizedBox(width: 12),
            SizedBox(width: 64, child: _Progress()),
          ],
        ]),
      ),
    ).animate(onPlay: (c) => active ? null : c.repeat(reverse: true))
        .shimmer(duration: 2600.ms, color: PP.goldBright.withValues(alpha: active ? 0 : .4));
  }
}

class _Progress extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(children: [
          Container(height: 4, color: PP.noir2.withValues(alpha: .8)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: kDemoDurationMs),
            curve: Curves.linear,
            builder: (_, v, __) => FractionallySizedBox(
              widthFactor: v,
              child: Container(height: 4, decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [PP.gold, PP.goldBright]))),
            ),
          ),
        ]),
      );
}
