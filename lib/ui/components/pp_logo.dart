import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Gold monogram with a slow shimmer sweep.
class PPMonogram extends StatelessWidget {
  final double size;
  const PPMonogram({super.key, this.size = 38});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(colors: [Color(0x33C9A24B), Colors.transparent]),
        border: Border.all(color: PP.gold.withValues(alpha: .6)),
      ),
      child: Text('PP', style: T.display(size * 0.42, c: PP.goldBright, w: 800)),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 3200.ms, color: PP.goldBright.withValues(alpha: .5), delay: 1200.ms);
  }
}

class PPWordmark extends StatelessWidget {
  final bool compact;
  const PPWordmark({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const PPMonogram(size: 34),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('PARIS PARADIS', style: T.caps(13, c: PP.champagne, w: 700, spacing: 0.22)),
        const SizedBox(height: 2),
        Text('THE OPERATING SYSTEM', style: T.caps(7.5, c: PP.gold, w: 600, spacing: 0.34)),
      ]),
    ]);
  }
}
