import 'package:flutter/material.dart';
import '../theme/tokens.dart';

// ════════════════════════════════════════════════════════════════
//  ENUMS
// ════════════════════════════════════════════════════════════════

enum Role {
  artist('Artist', 'Your numbers, calls, readiness & the canon.'),
  captain('Company Captain', 'Hold the line — cast, coverage, rehearsal.'),
  stageManager('Stage Manager', 'Call the show. Cues, holds, the running order.'),
  backstage('Backstage & Wardrobe', 'Quick-changes, costumes, props, the unseen craft.'),
  artDirector('Art Director', 'The whole room. Vision, canon, content, control.'),
  managementHr('HR & Management', 'Contracts, visas, payroll, the people machine.'),
  fnb('F&B & Floor', 'Tables, spend, service timed to the show.'),
  ceo('CEO', 'The cockpit. Revenue, cost, payback, the truth nightly.'),
  investor('Investor', 'The room as an asset — live payback, curated.');

  const Role(this.label, this.blurb);
  final String label;
  final String blurb;

  String get id => name;
}

enum Discipline { dancer, showgirl, acrobat, singer, musician }

extension DisciplineX on Discipline {
  String get label => switch (this) {
        Discipline.dancer => 'Dancer',
        Discipline.showgirl => 'Showgirl',
        Discipline.acrobat => 'Acrobat',
        Discipline.singer => 'Singer',
        Discipline.musician => 'Musician',
      };
  IconData get icon => switch (this) {
        Discipline.dancer => Icons.directions_walk_rounded,
        Discipline.showgirl => Icons.auto_awesome_rounded,
        Discipline.acrobat => Icons.air_rounded,
        Discipline.singer => Icons.mic_external_on_rounded,
        Discipline.musician => Icons.music_note_rounded,
      };
}

enum NumberType { fullCast, couple, solo, acrobatic, vocal }

extension NumberTypeX on NumberType {
  String get label => switch (this) {
        NumberType.fullCast => 'Full Cast',
        NumberType.couple => 'Couple',
        NumberType.solo => 'Solo',
        NumberType.acrobatic => 'Acrobatic',
        NumberType.vocal => 'Vocal',
      };
  Color get color => switch (this) {
        NumberType.fullCast => PP.goldBright,
        NumberType.couple => PP.rose,
        NumberType.solo => PP.champagne,
        NumberType.acrobatic => PP.teal,
        NumberType.vocal => PP.gold,
      };
}

enum ShowKind { cabaret, rouge }

extension ShowKindX on ShowKind {
  String get label => this == ShowKind.cabaret ? 'CABARET' : 'ROUGE';
  String get tagline => this == ShowKind.cabaret
      ? 'The flagship. Full spectacle.'
      : 'The romance edition. Sultry, couples-led.';
  Color get color => this == ShowKind.cabaret ? PP.goldBright : PP.rose;
  bool get isRouge => this == ShowKind.rouge;
}

enum Zone { standard, premium, vip, champagneRoom, mezzanine }

extension ZoneX on Zone {
  String get label => switch (this) {
        Zone.standard => 'Standard',
        Zone.premium => 'Premium',
        Zone.vip => 'VIP',
        Zone.champagneRoom => 'Champagne Room',
        Zone.mezzanine => 'Mezzanine',
      };
  int get minSpend => switch (this) {
        Zone.standard => 800,
        Zone.premium => 1000,
        Zone.vip => 1500,
        Zone.champagneRoom => 3000,
        Zone.mezzanine => 1000,
      };
  Color get color => switch (this) {
        Zone.standard => PP.muted,
        Zone.premium => PP.gold,
        Zone.vip => PP.goldBright,
        Zone.champagneRoom => PP.rose,
        Zone.mezzanine => PP.teal,
      };
}

enum CueDept { lx, snd, vid, fly, sfx }

extension CueDeptX on CueDept {
  String get tag => name.toUpperCase();
  Color get color => switch (this) {
        CueDept.lx => PP.goldBright,
        CueDept.snd => PP.teal,
        CueDept.vid => PP.rose,
        CueDept.fly => PP.gold,
        CueDept.sfx => PP.champagne,
      };
}

enum CueState { standby, go, done }

enum LiveStatus { off, standby, live }

enum InjuryStatus { fit, niggle, rehab, out }

extension InjuryStatusX on InjuryStatus {
  String get label => switch (this) {
        InjuryStatus.fit => 'Fit',
        InjuryStatus.niggle => 'Niggle',
        InjuryStatus.rehab => 'Rehab',
        InjuryStatus.out => 'Out',
      };
  Color get color => switch (this) {
        InjuryStatus.fit => PP.teal,
        InjuryStatus.niggle => PP.gold,
        InjuryStatus.rehab => PP.rose,
        InjuryStatus.out => PP.burgundy,
      };
}

// ════════════════════════════════════════════════════════════════
//  ENTITIES
// ════════════════════════════════════════════════════════════════

class Venue {
  final String name;
  final int seats;
  final Map<Zone, int> zoneSeats;
  const Venue({
    required this.name,
    required this.seats,
    required this.zoneSeats,
  });
}

class Artist {
  final String id;
  final String name;
  final Discipline discipline;
  final bool isMale;
  final int heightCm;
  final List<String> languages;
  final List<String> skills;
  final int salary;
  final DateTime contractStart;
  final DateTime contractEnd;
  final DateTime visaExpiry;
  final double readiness; // 0..1
  final InjuryStatus injury;
  final List<String> understudyFor; // number ids
  final bool isCaptain;

  const Artist({
    required this.id,
    required this.name,
    required this.discipline,
    required this.isMale,
    required this.heightCm,
    required this.languages,
    required this.skills,
    required this.salary,
    required this.contractStart,
    required this.contractEnd,
    required this.visaExpiry,
    required this.readiness,
    required this.injury,
    this.understudyFor = const [],
    this.isCaptain = false,
  });

  String get initials {
    final p = name.split(' ');
    return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
  }

  int daysToVisa(DateTime now) => visaExpiry.difference(now).inDays;
  int daysToContractEnd(DateTime now) => contractEnd.difference(now).inDays;
}

class CrewMember {
  final String id;
  final String name;
  final String role;
  final int salary;
  const CrewMember(this.id, this.name, this.role, this.salary);
}

class FormationPoint {
  final String castId;
  final double x; // 0..1 across stage
  final double y; // 0..1 depth
  const FormationPoint(this.castId, this.x, this.y);
}

class Cue {
  final CueDept dept;
  final String label;
  final double atSec; // offset into the number
  const Cue(this.dept, this.label, this.atSec);
}

class ShowNumber {
  final String id;
  final ShowKind show;
  final int block; // 1..3
  final int order;
  final String title;
  final String music;
  final String counts; // e.g. "8-count × 16"
  final List<String> castIds;
  final NumberType type;
  final String costumeVersion;
  final List<String> props;
  final String lightingMood;
  final int durationSec;
  final List<FormationPoint> formation;
  final List<Cue> cues;
  final String intent;

  const ShowNumber({
    required this.id,
    required this.show,
    required this.block,
    required this.order,
    required this.title,
    required this.music,
    required this.counts,
    required this.castIds,
    required this.type,
    required this.costumeVersion,
    required this.props,
    required this.lightingMood,
    required this.durationSec,
    required this.formation,
    required this.cues,
    required this.intent,
  });
}

class Show {
  final ShowKind kind;
  final List<int> nights; // weekday ints (Mon=1)
  const Show(this.kind, this.nights);
}

class ReservationTable {
  final String id;
  final int number;
  final Zone zone;
  final int seats;
  final double x; // 0..1 on the floor map
  final double y;
  const ReservationTable({
    required this.id,
    required this.number,
    required this.zone,
    required this.seats,
    required this.x,
    required this.y,
  });
}

class Reservation {
  final String tableId;
  final String partyName;
  final int covers;
  final double spend; // running spend tonight
  final bool seated;
  final bool walkIn;
  final bool vip;
  final String? note;
  const Reservation({
    required this.tableId,
    required this.partyName,
    required this.covers,
    required this.spend,
    required this.seated,
    this.walkIn = false,
    this.vip = false,
    this.note,
  });
}

class FinanceModel {
  final int companyPayroll; // 354,500
  final int crewPayroll; // 82,000
  final int music; // 60,000
  final int film; // 100,000
  final int monthlyRunLaunch; // 596,500
  final int monthlyRunSteady; // 496,500
  final int launchCapital; // ~1,100,000
  final double baseRevenueMonthly; // ~4.98M
  final int paybackTargetNight; // 10-14
  const FinanceModel({
    required this.companyPayroll,
    required this.crewPayroll,
    required this.music,
    required this.film,
    required this.monthlyRunLaunch,
    required this.monthlyRunSteady,
    required this.launchCapital,
    required this.baseRevenueMonthly,
    required this.paybackTargetNight,
  });

  int get departmentMonthly =>
      companyPayroll + crewPayroll + music + film;
}
