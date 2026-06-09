import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/pp_logo.dart';
import '../fx/grain.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) context.go('/signin');
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/signin'),
      child: Scaffold(
        backgroundColor: PP.noir,
        body: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: ppBackground())),
          const Positioned.fill(child: GrainOverlay()),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const PPMonogram(size: 96)
                  .animate()
                  .scale(begin: const Offset(.6, .6), end: const Offset(1, 1), duration: 900.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 700.ms),
              const SizedBox(height: 26),
              Text('PARIS PARADIS', style: T.caps(20, c: PP.champagne, w: 700, spacing: 0.32))
                  .animate().fadeIn(delay: 500.ms, duration: 700.ms).slideY(begin: 0.4, end: 0),
              const SizedBox(height: 8),
              Text('THE OPERATING SYSTEM', style: T.caps(9, c: PP.gold, w: 600, spacing: 0.4))
                  .animate().fadeIn(delay: 800.ms),
              const SizedBox(height: 40),
              SizedBox(width: 120, child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Stack(children: [
                  Container(height: 2, color: PP.hairline),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 2300),
                    builder: (_, v, __) => FractionallySizedBox(widthFactor: v, child: Container(height: 2, color: PP.gold)),
                  ),
                ]),
              )),
            ]),
          ),
        ]),
      ),
    );
  }
}
