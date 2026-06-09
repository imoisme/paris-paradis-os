import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// Soft radial "spotlight" that follows the cursor across the dark background.
/// No-op on touch devices (no hover events).
class CursorSpotlight extends StatefulWidget {
  final Widget child;
  const CursorSpotlight({super.key, required this.child});
  @override
  State<CursorSpotlight> createState() => _CursorSpotlightState();
}

class _CursorSpotlightState extends State<CursorSpotlight> {
  final _pos = ValueNotifier<Offset?>(null);

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onHover: (e) => _pos.value = e.position,
      onExit: (_) => _pos.value = null,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: ValueListenableBuilder<Offset?>(
                valueListenable: _pos,
                builder: (_, p, __) {
                  if (p == null) return const SizedBox.shrink();
                  return CustomPaint(painter: _SpotPainter(p));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotPainter extends CustomPainter {
  final Offset p;
  _SpotPainter(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: p, radius: 320);
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = RadialGradient(
        colors: [
          PP.gold.withValues(alpha: .07),
          PP.burgundy.withValues(alpha: .04),
          Colors.transparent,
        ],
        stops: const [0, .4, 1],
      ).createShader(rect);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _SpotPainter o) => o.p != p;
}
