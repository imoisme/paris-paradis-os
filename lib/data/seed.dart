import 'dart:math' as math;
import '../models/models.dart';

/// Deterministic seed so the demo is identical every launch.
class _Rng {
  int _s;
  _Rng(this._s);
  double next() {
    _s = (_s * 1103515245 + 12345) & 0x7fffffff;
    return _s / 0x7fffffff;
  }

  int range(int a, int b) => a + (next() * (b - a + 1)).floor();
  T pick<T>(List<T> l) => l[(next() * l.length).floor().clamp(0, l.length - 1)];
}

class SeedBundle {
  final Venue venue;
  final List<Artist> artists;
  final List<CrewMember> crew;
  final List<ShowNumber> numbers;
  final List<Show> shows;
  final List<ReservationTable> tables;
  final List<Reservation> reservations;
  final FinanceModel finance;
  const SeedBundle({
    required this.venue,
    required this.artists,
    required this.crew,
    required this.numbers,
    required this.shows,
    required this.tables,
    required this.reservations,
    required this.finance,
  });
}

SeedBundle buildSeed() {
  final today = DateTime(2026, 6, 9);
  final rng = _Rng(424242);

  // ── Venue ───────────────────────────────────────────────────────
  const venue = Venue(
    name: 'Paris Paradis',
    seats: 270,
    zoneSeats: {
      Zone.standard: 120,
      Zone.premium: 80,
      Zone.vip: 30,
      Zone.champagneRoom: 16,
      Zone.mezzanine: 24,
    },
  );

  // ── Artists (23) ────────────────────────────────────────────────
  final artists = <Artist>[];
  void addArtist(
    String id,
    String name,
    Discipline d,
    bool male,
    int salary, {
    int visaInDays = 120,
    int contractInDays = 22,
    InjuryStatus injury = InjuryStatus.fit,
    bool captain = false,
    double? readiness,
  }) {
    final h = male ? rng.range(180, 192) : rng.range(170, 180);
    final langPool = ['EN', 'AR', 'RU', 'IT', 'FR', 'ES'];
    final langs = <String>{'EN'};
    while (langs.length < rng.range(2, 3)) {
      langs.add(rng.pick(langPool));
    }
    final skillPool = [
      'Jazz', 'Contemporary', 'Ballroom', 'Commercial',
      'Aerial', 'Acro', 'Heels', 'Partnering', 'Vocal', 'Tap'
    ];
    final skills = <String>{};
    while (skills.length < rng.range(2, 4)) {
      skills.add(rng.pick(skillPool));
    }
    artists.add(Artist(
      id: id,
      name: name,
      discipline: d,
      isMale: male,
      heightCm: h,
      languages: langs.toList(),
      skills: skills.toList(),
      salary: salary,
      contractStart: DateTime(2026, 4, 1),
      contractEnd: today.add(Duration(days: contractInDays)),
      visaExpiry: today.add(Duration(days: visaInDays)),
      readiness: readiness ?? (rng.range(78, 99) / 100),
      injury: injury,
      isCaptain: captain,
    ));
  }

  // Dancers — 7 M, 7 F (one captain)
  addArtist('a01', 'Mateo Rivera', Discipline.dancer, true, 18000,
      captain: true, readiness: .97, contractInDays: 70);
  addArtist('a02', 'Dario Bellandi', Discipline.dancer, true, 15000);
  addArtist('a03', 'Luca Moretti', Discipline.dancer, true, 14000,
      injury: InjuryStatus.niggle);
  addArtist('a04', 'Andrei Volkov', Discipline.dancer, true, 16000,
      visaInDays: 5);
  addArtist('a05', 'Kwame Mensah', Discipline.dancer, true, 14000);
  addArtist('a06', 'Hiroshi Tanaka', Discipline.dancer, true, 13000);
  addArtist('a07', 'Sergei Orlov', Discipline.dancer, true, 15000,
      contractInDays: 70);
  addArtist('a08', 'Bianca Costa', Discipline.dancer, false, 15000);
  addArtist('a09', 'Noor Haddad', Discipline.dancer, false, 14000);
  addArtist('a10', 'Yelena Petrova', Discipline.dancer, false, 16000,
      visaInDays: 16);
  addArtist('a11', 'Camille Laurent', Discipline.dancer, false, 15000);
  addArtist('a12', 'Ananya Rao', Discipline.dancer, false, 13000,
      injury: InjuryStatus.rehab);
  addArtist('a13', 'Sofia Marchetti', Discipline.dancer, false, 14000);
  addArtist('a14', 'Mei Lin', Discipline.dancer, false, 15000);
  // Showgirls — 2 F
  addArtist('a15', 'Anastasia Belova', Discipline.showgirl, false, 14000);
  addArtist('a16', 'Delphine Aubry', Discipline.showgirl, false, 14000,
      visaInDays: 26);
  // Acrobats — 2 M, 2 F
  addArtist('a17', 'Viktor Kovac', Discipline.acrobat, true, 18000,
      readiness: .9);
  addArtist('a18', 'Tomas Novak', Discipline.acrobat, true, 16000);
  addArtist('a19', 'Larisa Ionescu', Discipline.acrobat, false, 17000);
  addArtist('a20', 'Ingrid Solberg', Discipline.acrobat, false, 16000,
      injury: InjuryStatus.niggle);
  // Singers — 1 M, 1 F
  addArtist('a21', 'Marcus Hale', Discipline.singer, true, 20000,
      readiness: .99, contractInDays: 70);
  addArtist('a22', 'Aaliyah Carter', Discipline.singer, false, 18000);
  // Musician — sax
  addArtist('a23', 'Idris Fontaine', Discipline.musician, true, 15000,
      readiness: .99, contractInDays: 70);

  // ── Crew ────────────────────────────────────────────────────────
  const crew = <CrewMember>[
    CrewMember('c1', 'Imo Elswisi', 'Art Director', 30000),
    CrewMember('c2', 'Elena Sokolova', 'Stage Manager', 17000),
    CrewMember('c3', 'Rashid & Maya', 'Backstage + Make-up', 14000),
    CrewMember('c4', 'Jonas Weber', 'Videographer', 10000),
    CrewMember('c5', 'Priya Anand', 'Photographer', 6000),
    CrewMember('c6', 'Theo Marsh', 'Graphic Designer', 5000),
  ];

  // ── Shows ───────────────────────────────────────────────────────
  const shows = <Show>[
    Show(ShowKind.cabaret, [2, 4, 6]), // Tue/Thu/Sat
    Show(ShowKind.rouge, [3, 5, 7]), // Wed/Fri/Sun
  ];

  // ── Numbers (27 per show) ───────────────────────────────────────
  final dancerM = artists.where((a) => a.discipline == Discipline.dancer && a.isMale).toList();
  final dancerF = artists.where((a) => a.discipline == Discipline.dancer && !a.isMale).toList();
  final acros = artists.where((a) => a.discipline == Discipline.acrobat).toList();
  final singers = artists.where((a) => a.discipline == Discipline.singer).toList();
  final showgirls = artists.where((a) => a.discipline == Discipline.showgirl).toList();
  final all = artists.where((a) => a.discipline != Discipline.musician).toList();

  const titlesCab = [
    'The Recognition', 'Gold Rush', 'Smoke & Mirrors', 'La Machine',
    'Champagne Supernova', 'The Turn', 'Velvet Engine', 'Mirage',
    'The Encore', 'Paris by Night', 'Brass & Bone', 'Carousel',
    'The Reveal', 'Diamond Dust', 'Crescendo'
  ];
  const titlesRouge = [
    'Rouge', 'Deux', 'Slow Burn', 'The Letter', 'Crimson',
    'Tango Noir', 'Whisper', 'The Vow', 'Skin & Silk',
    'Last Dance', 'Velour', 'Embers', 'The Affair', 'Sultry', 'Adieu'
  ];
  const moods = ['Deep amber wash', 'Cold blue isolation', 'Crimson flood',
    'Single key special', 'Gold sweep', 'Smoke + gobo break-up', 'Strobe peak'];
  const musics = ['Live sax + track', 'Orchestral bed', 'Electro-swing',
    'Piano & strings', 'Brass big-band', 'Ambient + percussion', 'Vocal a cappella'];
  const propPool = ['Champagne tower', 'Aerial silk', 'Feather fans',
    'Cane & top hat', 'Mirror panels', 'Chaise', 'The transformable cage', 'Confetti drop'];

  final numbers = <ShowNumber>[];
  List<FormationPoint> mkFormation(List<String> ids) {
    if (ids.isEmpty) return const [];
    final n = ids.length;
    final cols = math.max(1, math.sqrt(n).ceil());
    final pts = <FormationPoint>[];
    for (var i = 0; i < n; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      final rows = (n / cols).ceil();
      final x = cols == 1 ? .5 : .15 + (col / (cols - 1)) * .7;
      final y = rows == 1 ? .5 : .25 + (row / (rows - 1)) * .55;
      pts.add(FormationPoint(ids[i], x, y));
    }
    return pts;
  }

  List<Cue> mkCues(NumberType type, int block, int order) {
    final cues = <Cue>[
      const Cue(CueDept.lx, 'House to ½ — special up', 0),
      const Cue(CueDept.snd, 'Music GO', 0.5),
    ];
    if (type == NumberType.acrobatic) {
      cues.add(const Cue(CueDept.fly, 'Silk in — rig check', 4));
      cues.add(const Cue(CueDept.lx, 'Cold wash + follow', 12));
    }
    if (type == NumberType.vocal) {
      cues.add(const Cue(CueDept.snd, 'Vocal mic live', 3));
    }
    if (type == NumberType.fullCast) {
      cues.add(const Cue(CueDept.vid, 'Upstage content roll', 6));
      cues.add(const Cue(CueDept.sfx, 'Confetti / haze burst', 20));
    }
    cues.add(const Cue(CueDept.lx, 'Build to peak', 30));
    return cues;
  }

  for (final show in shows) {
    final titles = show.kind == ShowKind.cabaret ? titlesCab : titlesRouge;
    var ti = 0;
    for (var block = 1; block <= 3; block++) {
      for (var order = 1; order <= 9; order++) {
        // type distribution: openers/closers full cast, sprinkle others
        NumberType type;
        if (order == 1 || order == 9) {
          type = NumberType.fullCast;
        } else if (order == 5) {
          type = NumberType.acrobatic;
        } else if (order == 3 || order == 7) {
          type = NumberType.couple;
        } else if (order == 4) {
          type = NumberType.vocal;
        } else if (order == 6) {
          type = NumberType.solo;
        } else {
          type = rng.pick([NumberType.fullCast, NumberType.couple, NumberType.acrobatic]);
        }

        List<String> cast;
        switch (type) {
          case NumberType.fullCast:
            cast = [...all.map((a) => a.id)];
            break;
          case NumberType.couple:
            cast = [rng.pick(dancerM).id, rng.pick(dancerF).id];
            break;
          case NumberType.solo:
            cast = [rng.pick(show.kind == ShowKind.rouge ? dancerF : all).id];
            break;
          case NumberType.acrobatic:
            cast = acros.map((a) => a.id).take(rng.range(2, 4)).toList();
            break;
          case NumberType.vocal:
            cast = [rng.pick(singers).id, if (rng.next() > .5) rng.pick(showgirls).id];
            break;
        }

        final id = '${show.kind.name}-b${block}n$order';
        numbers.add(ShowNumber(
          id: id,
          show: show.kind,
          block: block,
          order: order,
          title: titles[ti % titles.length],
          music: rng.pick(musics),
          counts: '8-count × ${rng.range(8, 24)}',
          castIds: cast,
          type: type,
          costumeVersion: '${show.kind.label} · v${block}.$order',
          props: type == NumberType.fullCast || type == NumberType.acrobatic
              ? [rng.pick(propPool), rng.pick(propPool)]
              : [rng.pick(propPool)],
          lightingMood: rng.pick(moods),
          durationSec: rng.range(150, 330),
          formation: mkFormation(cast),
          cues: mkCues(type, block, order),
          intent: type == NumberType.couple
              ? 'Tension. The room should hold its breath.'
              : type == NumberType.acrobatic
                  ? 'Danger sells. Gasp, then applause.'
                  : type == NumberType.solo
                      ? 'Virtuosity in isolation — one body, full house.'
                      : type == NumberType.vocal
                          ? 'Emotional centre — let the lyric land.'
                          : 'Overwhelm. Scale, gold, the complete Déjà Vu.',
        ));
        ti++;
      }
    }
  }

  // ── Tables (270 seats) ──────────────────────────────────────────
  final tables = <ReservationTable>[];
  var tNum = 1;
  void addZone(Zone z, int rows, int cols, double y0, double y1, int seatsEach) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x = cols == 1 ? .5 : .08 + (c / (cols - 1)) * .84;
        final y = rows == 1 ? (y0 + y1) / 2 : y0 + (r / (rows - 1)) * (y1 - y0);
        tables.add(ReservationTable(
          id: 't$tNum', number: tNum, zone: z, seats: seatsEach, x: x, y: y));
        tNum++;
      }
    }
  }

  // stage is at top (y≈0). Front zones closest to stage.
  addZone(Zone.vip, 1, 5, .16, .16, 6); // 30 seats, 5 tables front
  addZone(Zone.premium, 2, 5, .26, .40, 8); // 80 seats, 10 tables
  addZone(Zone.standard, 3, 6, .50, .76, 6); // ~108, then add filler
  addZone(Zone.standard, 1, 2, .84, .84, 6); // 12 → 120 standard
  addZone(Zone.mezzanine, 1, 4, .92, .92, 6); // 24
  addZone(Zone.champagneRoom, 1, 2, .50, .50, 8); // 16, side cluster
  // nudge champagne room to the side
  // (positions handled in painter; keep simple)

  // ── Reservations (~85% weekend) ─────────────────────────────────
  const parties = [
    'Al Maktoum Party', 'Volkov Group', 'The Hendersons', 'Sheikha R.',
    'Marchetti +6', 'Bin Saeed', 'Laurent Co.', 'The Rossi Table',
    'Okafor Group', 'Nakamura +4', 'Dubois Party', 'The Kapoors',
    'Petrov Family', 'Hassan VIP', 'The Lindqvists', 'Moreau +2',
    'Khan Group', 'The Silvas', 'Aziz Party', 'Romano +8', 'Walk-in',
    'The Bennetts', 'Farouk Group', 'Chen +5', 'The Adebayos'
  ];
  final reservations = <Reservation>[];
  var pi = 0;
  for (final t in tables) {
    final occupied = rng.next() < .85;
    if (!occupied) continue;
    final walkIn = rng.next() < .12;
    final covers = math.min(t.seats, rng.range(2, t.seats));
    final min = t.zone.minSpend * covers;
    // spend distribution: most above min, some below (upsell flag)
    final factor = rng.next() < .2 ? rng.range(60, 95) / 100 : rng.range(100, 220) / 100;
    final spend = (min * factor).roundToDouble();
    reservations.add(Reservation(
      tableId: t.id,
      partyName: walkIn ? 'Walk-in' : parties[pi % parties.length],
      covers: covers,
      spend: spend,
      seated: rng.next() < .8,
      walkIn: walkIn,
      vip: t.zone == Zone.vip || t.zone == Zone.champagneRoom,
      note: factor < 1 ? 'Below min — upsell' : null,
    ));
    pi++;
  }

  // ── Finance ─────────────────────────────────────────────────────
  const finance = FinanceModel(
    companyPayroll: 354500,
    crewPayroll: 82000,
    music: 60000,
    film: 100000,
    monthlyRunLaunch: 596500,
    monthlyRunSteady: 496500,
    launchCapital: 1100000,
    baseRevenueMonthly: 4980000,
    paybackTargetNight: 12,
  );

  return SeedBundle(
    venue: venue,
    artists: artists,
    crew: crew,
    numbers: numbers,
    shows: shows,
    tables: tables,
    reservations: reservations,
    finance: finance,
  );
}
