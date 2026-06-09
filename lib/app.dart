import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'state/providers.dart';
import 'theme/app_theme.dart';
import 'ui/components/demo_overlay.dart';

class ParisParadisApp extends ConsumerWidget {
  const ParisParadisApp({super.key});

  void _togglePalette(WidgetRef ref) {
    final n = ref.read(paletteOpenProvider.notifier);
    n.state = !n.state;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Paris Paradis OS',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      builder: (context, child) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () => _togglePalette(ref),
          const SingleActivator(LogicalKeyboardKey.keyK, control: true): () => _togglePalette(ref),
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child ?? const SizedBox.shrink(),
              if (kBootRoute.isEmpty && !kShotMode) const DemoOverlay(),
            ],
          ),
        ),
      ),
    );
  }
}
