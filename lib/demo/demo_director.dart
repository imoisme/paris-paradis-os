import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../router/app_router.dart';
import '../state/providers.dart';

/// Visibility + caption state for the hands-free investor demo.
final demoActiveProvider = StateProvider<bool>((ref) => false);
final demoCaptionProvider = StateProvider<String?>((ref) => null);

/// Total run length (ms) — used for the progress bar.
const kDemoDurationMs = 93000;

/// Drives a scripted, repeatable ~90s investor sequence entirely offline.
/// Navigates via the GoRouter instance (no BuildContext needed) and pilots the
/// realtime ShowClock so a whole night plays at 60× inside the run.
class DemoDirector {
  DemoDirector(this.ref);
  final Ref ref;
  final List<Timer> _timers = [];
  bool _running = false;

  void start() {
    if (_running) return;
    _running = true;
    final router = ref.read(routerProvider);
    final role = ref.read(currentRoleProvider.notifier);
    final clock = ref.read(showClockProvider);
    void cap(String s) => ref.read(demoCaptionProvider.notifier).state = s;

    ref.read(demoActiveProvider.notifier).state = true;
    clock.reset(); // fresh night every run → fully repeatable

    final steps = <(int, void Function())>[
      (0, () {
        role.state = null;
        router.go('/');
        cap('Enter as…  ·  nine seats in the house');
      }),
      (6000, () {
        role.state = Role.ceo;
        router.go('/home/ceo_cockpit');
        cap('CEO Cockpit — the truth, nightly');
      }),
      (19000, () {
        role.state = Role.investor;
        router.go('/home/inv_portal');
        cap('Investor — your capital, recovering live');
      }),
      (31000, () {
        role.state = Role.stageManager;
        router.go('/home/sm_console');
        cap('Tonight — the calling console');
      }),
      (34000, () {
        clock.setSpeed(60);
        final live = clock.last?.isShowtime ?? false;
        if (!live) clock.toggleShowtime();
        cap('SHOWTIME · 60×  —  a full night in seconds');
      }),
      (76000, () {
        role.state = Role.artDirector;
        router.go('/home/ad_overview');
        cap('Art Director — the whole room, one head');
      }),
      (88000, () {
        if (clock.last?.isShowtime ?? false) clock.toggleShowtime();
        clock.setSpeed(8);
        cap('DÉJÀ VU · Paris Paradis OS');
      }),
      (kDemoDurationMs, stop),
    ];

    for (final s in steps) {
      _timers.add(Timer(Duration(milliseconds: s.$1), s.$2));
    }
  }

  void stop() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    _running = false;
    ref.read(demoActiveProvider.notifier).state = false;
    ref.read(demoCaptionProvider.notifier).state = null;
  }

  void toggle() => _running ? stop() : start();
  bool get running => _running;
}

final demoDirectorProvider = Provider<DemoDirector>((ref) {
  final d = DemoDirector(ref);
  ref.onDispose(d.stop);
  return d;
});
