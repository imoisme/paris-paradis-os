import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/data_source.dart';
import '../data/local_data_source.dart';
import '../models/models.dart';
import '../realtime/show_clock.dart';
import '../ui/shell/nav.dart';

/// Deep-link target screen id via `--dart-define=screen=<role>/<id>` or
/// `--dart-define=route=<id>`. Empty → normal boot to splash → sign-in.
const _bootScreenDefine = String.fromEnvironment('screen');
const _bootRouteDefine = String.fromEnvironment('route');
final String kBootRoute =
    (_bootScreenDefine.isNotEmpty ? _bootScreenDefine : _bootRouteDefine)
        .split('/')
        .last;

/// Screenshot mode (web): allow direct /home/:id and auto-assign a role.
const bool kShotMode = bool.fromEnvironment('shots');

Role? _bootRole() => kBootRoute.isNotEmpty
    ? roleForScreen(kBootRoute)
    : (kShotMode ? Role.artDirector : null);

/// Swap this single line for a SupabaseDataSource later.
final dataSourceProvider = Provider<DataSource>((ref) => LocalDataSource());

final showClockProvider = Provider<ShowClock>((ref) {
  final clock = ShowClock(ref.watch(dataSourceProvider));
  ref.onDispose(clock.dispose);
  return clock;
});

/// Live tonight snapshot — seeds the last value immediately for late listeners.
final tonightProvider = StreamProvider<TonightState>((ref) async* {
  final clock = ref.watch(showClockProvider);
  final seed = clock.last;
  if (seed != null) yield seed;
  yield* clock.stream;
});

/// Current session role (null → role-picker).
final currentRoleProvider = StateProvider<Role?>((ref) => _bootRole());

/// ⌘K command palette visibility.
final paletteOpenProvider = StateProvider<bool>((ref) => false);

/// Convenience read-throughs.
final venueProvider = Provider((ref) => ref.watch(dataSourceProvider).venue);
final financeProvider = Provider((ref) => ref.watch(dataSourceProvider).finance);
final artistsProvider = Provider((ref) => ref.watch(dataSourceProvider).artists);
