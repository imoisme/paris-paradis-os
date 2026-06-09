import '../models/models.dart';

/// Clean data boundary. The whole UI talks to this — swap [LocalDataSource]
/// for a `SupabaseDataSource` later without touching a single widget.
abstract class DataSource {
  Venue get venue;
  List<Artist> get artists;
  List<CrewMember> get crew;
  List<ShowNumber> get numbers;
  List<Show> get shows;
  List<ReservationTable> get tables;
  List<Reservation> get reservations;
  FinanceModel get finance;

  // Convenience lookups
  Artist? artistById(String id);
  List<ShowNumber> numbersForShow(ShowKind kind);
  List<ShowNumber> numbersForBlock(ShowKind kind, int block);
  Reservation? reservationForTable(String tableId);
  ShowKind showForWeekday(int weekday); // Mon=1..Sun=7; throws-free
}
