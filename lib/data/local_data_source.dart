import '../models/models.dart';
import 'data_source.dart';
import 'seed.dart';

/// In-memory, offline implementation backed by the deterministic seed.
class LocalDataSource implements DataSource {
  LocalDataSource() : _seed = buildSeed();
  final SeedBundle _seed;

  @override
  Venue get venue => _seed.venue;
  @override
  List<Artist> get artists => _seed.artists;
  @override
  List<CrewMember> get crew => _seed.crew;
  @override
  List<ShowNumber> get numbers => _seed.numbers;
  @override
  List<Show> get shows => _seed.shows;
  @override
  List<ReservationTable> get tables => _seed.tables;
  @override
  List<Reservation> get reservations => _seed.reservations;
  @override
  FinanceModel get finance => _seed.finance;

  late final Map<String, Artist> _artistIndex = {
    for (final a in artists) a.id: a
  };
  late final Map<String, Reservation> _resIndex = {
    for (final r in reservations) r.tableId: r
  };

  @override
  Artist? artistById(String id) => _artistIndex[id];

  @override
  List<ShowNumber> numbersForShow(ShowKind kind) =>
      numbers.where((n) => n.show == kind).toList()
        ..sort((a, b) =>
            a.block != b.block ? a.block - b.block : a.order - b.order);

  @override
  List<ShowNumber> numbersForBlock(ShowKind kind, int block) =>
      numbersForShow(kind).where((n) => n.block == block).toList();

  @override
  Reservation? reservationForTable(String tableId) => _resIndex[tableId];

  @override
  ShowKind showForWeekday(int weekday) {
    for (final s in shows) {
      if (s.nights.contains(weekday)) return s.kind;
    }
    // Monday dark — default to the upcoming flagship for previews.
    return ShowKind.cabaret;
  }
}
