import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Flip-digit live clock. Each digit slides/fades when it changes.
class FlipClock extends StatelessWidget {
  final DateTime time;
  final double size;
  final bool seconds;
  final Color color;
  const FlipClock({
    super.key,
    required this.time,
    this.size = 22,
    this.seconds = true,
    this.color = PP.champagne,
  });

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hh = two(time.hour), mm = two(time.minute), ss = two(time.second);
    final chars = <String>[...hh.split(''), ':', ...mm.split(''), if (seconds) ':', if (seconds) ...ss.split('')];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final c in chars) _Cell(c, size, color)],
    );
  }
}

class _Cell extends StatelessWidget {
  final String char;
  final double size;
  final Color color;
  const _Cell(this.char, this.size, this.color);

  @override
  Widget build(BuildContext context) {
    if (char == ':') {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: size * 0.08),
        child: Text(':', style: T.num(size, c: color.withValues(alpha: .55))),
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1.2),
      width: size * 0.82,
      height: size * 1.35,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: PP.noir2.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: PP.hairline),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        transitionBuilder: (child, anim) => ClipRect(
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.7), end: Offset.zero).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: FadeTransition(opacity: anim, child: child),
          ),
        ),
        child: Text(char, key: ValueKey(char), style: T.num(size, c: color)),
      ),
    );
  }
}
