import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Animated number that count-ups whenever its [value] changes.
class CountUp extends StatelessWidget {
  final double value;
  final String Function(double) format;
  final TextStyle? style;
  final Duration duration;
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(format(v), style: style ?? T.stat),
    );
  }
}

/// A labelled statistic tile with an animated value.
class StatTile extends StatelessWidget {
  final String label;
  final double value;
  final String Function(double) format;
  final Color? color;
  final String? sub;
  final IconData? icon;
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.format,
    this.color,
    this.sub,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: PP.muted),
            const SizedBox(width: 6),
          ],
          Expanded(child: Text(label.toUpperCase(), style: T.label)),
        ]),
        const SizedBox(height: 8),
        CountUp(
          value: value,
          format: format,
          style: T.stat.copyWith(color: color ?? PP.goldBright),
        ),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(sub!, style: T.bodyXs),
        ],
      ],
    );
  }
}
